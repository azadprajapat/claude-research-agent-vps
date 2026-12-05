#!/usr/bin/env bash
# Create a research workspace for the agent. Run as the user that runs the agent (after bootstrap.sh and `claude` login):
#
#   bash setup/new-project.sh
#
# Asks for: a short name, the GitHub repo (owner/name, private, already created, EMPTY), your first name,
# your research question, schedule. Then it:
#   1. makes a deploy key for the repo and clones it to ~/work/<name>
#   2. fills the workspace from template/ (CLAUDE.md, state files, skills, run scripts)
#   3. creates a Lean 4 + Mathlib project in proofs/ (downloads the prebuilt Mathlib cache, ~5 GB)
#   4. stores your GitHub token (issues API) in ~/.config/github/agent-token and creates the issue labels
#   5. first commit + push, cron jobs (runs + hourly sync), Remote Control service
# Every step can be re-run; existing files are not overwritten.
set -euo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd)
export PATH="$HOME/.local/bin:$HOME/.elan/bin:$HOME/work/venv/bin:$PATH"

ask() { local v; read -r -p "$1${2:+ [$2]}: " v; echo "${v:-${2:-}}"; }
echo "== New research agent workspace =="
NAME=$(ask "Short name (letters/digits/-, e.g. research)" "research")
REPO=$(ask "GitHub repo, owner/name (create it first: private, empty)")
OWNER=$(ask "Your first name (the agent addresses you with it)")
echo "Your research question / programme in 1–3 sentences (one line):"
read -r QUESTION
TZ_=$(ask "Time zone" "$(timedatectl show -p Timezone --value 2>/dev/null || echo UTC)")
EVERY=$(ask "Run every N hours" "2")
MODEL=$(ask "Model" "claude-opus-5-5")
DIR="$HOME/work/$NAME"
[ -n "$REPO" ] && [ -n "$OWNER" ] || { echo "repo and name are required"; exit 1; }

# 1. Deploy key + clone ---------------------------------------------------------------------------------------
KEY="$HOME/.ssh/${NAME}_deploy"
HOSTALIAS="github-$NAME"
mkdir -p ~/.ssh && chmod 700 ~/.ssh
if [ ! -f "$KEY" ]; then
  ssh-keygen -q -t ed25519 -N "" -C "agent-$NAME@$(hostname)" -f "$KEY"
  cat >> ~/.ssh/config <<EOF

Host $HOSTALIAS
    HostName github.com
    User git
    IdentityFile $KEY
    IdentitiesOnly yes
EOF
  chmod 600 ~/.ssh/config
  ssh-keyscan -q github.com >> ~/.ssh/known_hosts 2>/dev/null
fi
echo
echo "---- Add this DEPLOY KEY to https://github.com/$REPO/settings/keys  (tick 'Allow write access') ----"
cat "$KEY.pub"
echo "-------------------------------------------------------------------------------------------------"
read -r -p "Press Enter when added... "
if [ ! -d "$DIR/.git" ]; then
  git clone "git@$HOSTALIAS:$REPO.git" "$DIR" 2>/dev/null || { mkdir -p "$DIR"; git -C "$DIR" init -q -b main; git -C "$DIR" remote add origin "git@$HOSTALIAS:$REPO.git"; }
fi
cd "$DIR"
git config user.name  >/dev/null || git config user.name  "$NAME agent"
git config user.email >/dev/null || git config user.email "agent-$NAME@users.noreply.github.com"
git checkout -q -B main 2>/dev/null || true

# 2. Template ---------------------------------------------------------------------------------------------------
cp -rn "$HERE/template/." "$DIR/"
"$HOME/work/venv/bin/python" - "$DIR" <<EOF
import os, sys
root = sys.argv[1]
subs = {"{{NAME}}": """$NAME""", "{{REPO}}": """$REPO""", "{{OWNER}}": """$OWNER""",
        "{{QUESTION}}": """$QUESTION""", "{{DIR}}": """$DIR""", "{{HOME}}": os.path.expanduser("~"),
        "{{TZ}}": """$TZ_""", "{{EVERY}}": """$EVERY""", "{{MODEL}}": """$MODEL"""}
for d, _, files in os.walk(root):
    if "/.git" in d or "/proofs/.lake" in d: continue
    for f in files:
        p = os.path.join(d, f)
        try: s = open(p, encoding="utf-8").read()
        except (UnicodeDecodeError, OSError): continue
        t = s
        for k, v in subs.items(): t = t.replace(k, v)
        if t != s: open(p, "w", encoding="utf-8").write(t)
EOF
chmod +x run-agent.sh tools/*.sh tools/*.py

# 3. Lean 4 + Mathlib -------------------------------------------------------------------------------------------
if [ ! -f proofs/lakefile.toml ] && [ ! -f proofs/lakefile.lean ]; then
  echo "==> Creating Lean + Mathlib project in proofs/ (downloads the prebuilt Mathlib cache, several GB, 5–15 min)"
  mv proofs/README.md /tmp/proofs-README.$$ 2>/dev/null || true
  rmdir proofs 2>/dev/null || true
  lake +leanprover-community/mathlib4:lean-toolchain new proofs math
  rm -rf proofs/.git
  mv /tmp/proofs-README.$$ proofs/README.md 2>/dev/null || true
  (cd proofs && lake exe cache get && lake build) || echo "!! Lean setup incomplete: cd $DIR/proofs && lake exe cache get"
fi

# 4. GitHub token + labels --------------------------------------------------------------------------------------
TOKF="$HOME/.config/github/agent-token"
if [ ! -s "$TOKF" ]; then
  echo "Paste a fine-grained GitHub token for $REPO (Issues: read/write, Metadata: read). Input is hidden:"
  read -r -s TOKEN; echo
  mkdir -p "$(dirname "$TOKF")" && umask 077 && printf '%s' "$TOKEN" > "$TOKF" && chmod 600 "$TOKF"
fi
api() { curl -s -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $(cat "$TOKF")" -H "Accept: application/vnd.github+json" "$@"; }
for spec in "goal:0e8a16:Goal for the agent (only you create these)" "needs-you:d93f0b:Agent needs a decision from you" \
            "responded:1d76db:You answered; agent's turn" "agent-working:5319e7:Agent is acting on it" \
            "paused:cccccc:Kept, not worked on" "reading:fbca04:Your own study, agent does not work on it" \
            "P1:b60205:Priority 1" "P2:e99695:Priority 2" "P3:f9d0c4:Priority 3"; do
  IFS=: read -r ln lc ld <<< "$spec"
  code=$(api -X POST "https://api.github.com/repos/$REPO/labels" -d "{\"name\":\"$ln\",\"color\":\"$lc\",\"description\":\"$ld\"}")
  echo "label $ln: $code (201 = created, 422 = exists)"
done

# 5. First commit, cron, Remote Control -------------------------------------------------------------------------
git add -A && git commit -q -m "Research agent workspace from template" || true
git push -q -u origin main || echo "!! push failed: check the deploy key has write access"

CRON_FILE=$(mktemp)
crontab -l 2>/dev/null | grep -v "$DIR/" > "$CRON_FILE" || true
cat >> "$CRON_FILE" <<EOF
CRON_TZ=$TZ_
0 */$EVERY * * * $DIR/run-agent.sh >/dev/null 2>&1
30 * * * * $DIR/tools/sync.sh >/dev/null 2>&1
EOF
crontab "$CRON_FILE" && rm -f "$CRON_FILE"
echo "cron: runs every $EVERY h at :00 (only when a goal is pending), sync at :30"

UNIT=/etc/systemd/system/claude-rc-$NAME.service
sed "s#{{USER}}#$(id -un)#g" tools/claude-rc.service > /tmp/claude-rc-$NAME.service
if [ "$(id -u)" = 0 ]; then
  install -m 644 /tmp/claude-rc-$NAME.service "$UNIT" && systemctl daemon-reload && systemctl enable --now "claude-rc-$NAME"
  echo "Remote Control service claude-rc-$NAME started"
else
  echo "Install the Remote Control service as root:"
  echo "  sudo install -m 644 /tmp/claude-rc-$NAME.service $UNIT && sudo systemctl daemon-reload && sudo systemctl enable --now claude-rc-$NAME"
fi

cat <<EOF

Workspace ready: $DIR
Next:
  1. cd $DIR && claude     -> accept "trust this folder", then /exit   (needed once before scheduled runs)
  2. Open a GitHub issue in $REPO with labels  goal + P1  describing the first goal
  3. Test one run now:     FORCE=1 $DIR/run-agent.sh ; tail -f $DIR/logs/run-*.log
  4. In the Claude app: Code -> Remote Control -> "$NAME" to chat with the workspace (docs/07)
EOF
