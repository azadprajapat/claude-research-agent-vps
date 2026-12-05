#!/usr/bin/env bash
# Research agent: one run = one research iteration, started as a background Claude Code session.
# Scheduled by cron every {{EVERY}} h (crontab -l). When the iteration is done: transcript -> transcripts/<run>.md,
# commit, push. The session stays open so you can keep chatting in it; the previous run's session is stopped
# at the next run.
#   Manual run:            FORCE=1 ./run-agent.sh          (ignores "nothing pending")
#   Custom prompt:         PROMPT="..." FORCE=1 ./run-agent.sh
#   Longer time limit:     MAX_MIN=150 ./run-agent.sh
set -u
cd {{DIR}} || exit 1
export PATH="$HOME/.local/bin:$HOME/.elan/bin:$HOME/work/venv/bin:/usr/local/bin:/usr/bin:/bin"
PY=$HOME/work/venv/bin/python
CLAUDE="$HOME/.local/bin/claude"
STAMP=$(date +%Y-%m-%d-%H%M)
NAME="{{NAME}} run $(date '+%a %d %b %H:%M')"
mkdir -p logs transcripts reports
LOG="logs/run-$STAMP.log"
LOCK=/tmp/{{NAME}}-agent.lock
MAX_MIN=${MAX_MIN:-90}
PROMPT="${PROMPT:-Scheduled research iteration. Run id: $STAMP. Follow CLAUDE.md and run the research-iteration skill completely, including the hand-off. Name the report reports/$STAMP.md. When finished, end with a short summary for {{OWNER}}: what you did, the key result, and what (if anything) you need from them.}"

exec 9>"$LOCK"
flock -n 9 || { echo "$STAMP another run is active, skipping" >> logs/skipped.log; exit 0; }

# 0. Skip when nothing is pending (FORCE=1 overrides, e.g. for manual runs).
git pull -q --rebase origin main >/dev/null 2>&1 || git rebase --abort 2>/dev/null
if [ "${FORCE:-0}" != "1" ]; then
  REASON=$(tools/has_pending.sh) || { echo "$STAMP skipped: $REASON" >> logs/skipped.log; exit 0; }
fi

# Usage rule: no autonomous run while Claude usage (5-hour or 7-day window) is above 60 % (CLAUDE_USAGE_MAX to change).
if [ -x /usr/local/bin/claude-usage-gate ]; then
  REASON_USAGE=$(/usr/local/bin/claude-usage-gate {{NAME}}) || { echo "$STAMP skipped: $REASON_USAGE" >> logs/skipped.log; exit 0; }
fi

# Small VPS, maybe shared with other agents: wait up to 20 min for >= 600 MB available memory.
for _ in $(seq 40); do
  AVAIL=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)
  [ "${AVAIL:-0}" -ge 600 ] && break
  sleep 30
done
[ "${AVAIL:-0}" -lt 600 ] && { echo "$STAMP skipped: low memory (${AVAIL} MB)" >> logs/skipped.log; exit 0; }

# 1. Stop sessions of earlier runs (frees RAM).
if [ -f logs/sessions.txt ]; then
  while read -r old; do
    [ -n "$old" ] && { "$CLAUDE" stop "$old" </dev/null >/dev/null 2>&1; "$CLAUDE" rm "$old" </dev/null >/dev/null 2>&1; }
  done < logs/sessions.txt
  : > logs/sessions.txt
fi

# 2. Sync: pick up edits made on GitHub, snapshot local/chat edits.
git add -A && git commit -q -m "snapshot before iteration $STAMP" 2>/dev/null
git pull -q --rebase origin main >> "$LOG" 2>&1 || { git rebase --abort 2>/dev/null; echo "pull failed" >> "$LOG"; }

# 3. Start the iteration as a background session. The agent may NOT run git (this script commits) and has a
#    short allow-list of shell commands; everything else is decided by the permission mode.
CFLAGS=(--model {{MODEL}} --permission-mode auto --disallowedTools "EnterWorktree ExitWorktree"
  --allowedTools "Read Write Edit Glob Grep WebSearch WebFetch Skill Bash($PY:*) Bash(python:*) Bash(python3:*) Bash(mkdir:*) Bash(ls:*) Bash(wc:*) Bash(pdftotext:*) Bash(curl:*) Bash(date:*) Bash(git rev-parse:*) Bash(git log:*) Bash(git diff:*) Bash(lake:*) Bash(timeout:*) Bash($HOME/.local/bin/tectonic:*) Bash(tectonic:*)")
OUT=$("$CLAUDE" "$PROMPT" --bg "${CFLAGS[@]}" </dev/null 2>&1)
echo "$OUT" >> "$LOG"
ID=$(echo "$OUT" | grep -oE 'backgrounded · [0-9a-f]+' | awk '{print $3}')
[ -z "$ID" ] && { echo "failed to start session" >> "$LOG"; exit 1; }
echo "$ID" >> logs/sessions.txt
echo "session $ID '$NAME'" >> "$LOG"

# 4. Wait until the session finishes its turn, or MAX_MIN minutes. A session that dies (API error) or stalls is
#    resumed up to twice (/usr/local/lib/claude-agent-wait.sh).
. /usr/local/lib/claude-agent-wait.sh
wait_session
echo "final state: ${STATE:-?}" >> "$LOG"

# 4b. Safety net: if the session worked in a git worktree, bring its changes into main.
for wt in .claude/worktrees/*/; do
  [ -d "$wt" ] || continue
  BR=$(git -C "$wt" rev-parse --abbrev-ref HEAD 2>/dev/null) || continue
  git -C "$wt" add -A && git -C "$wt" commit -q -m "work from worktree $(basename "$wt")" 2>/dev/null
  git merge -q --no-edit "$BR" >> "$LOG" 2>&1 && echo "merged worktree $BR" >> "$LOG" || { git merge --abort 2>/dev/null; echo "MERGE FAILED for $BR" >> "$LOG"; }
done

# 5. Transcript of the session (reasoning, tool calls, results).
SID=$("$CLAUDE" agents --json </dev/null 2>/dev/null | $PY -c "
import json,sys
for a in json.load(sys.stdin):
    if a.get('id')=='$ID': print(a.get('sessionId','')); break" 2>/dev/null)
SRC=$(ls -t ~/.claude/projects/*/"${SID:-$ID}"*.jsonl 2>/dev/null | head -1)
[ -n "$SRC" ] && $PY tools/transcript.py "$SRC" "transcripts/$STAMP.md" >> "$LOG" 2>&1

# 5b. Reading tracker: list new reports/reviews under "To read" in READING.md.
$PY tools/track_reading.py >> "$LOG" 2>&1

# 6. Commit and push.
git add -A
SUMMARY=$(grep -m1 '^- ' PROGRESS.md 2>/dev/null | cut -c3-140)
FLAG=""
sed -n '/^## Open/,/^## /p' NEEDS-YOU.md 2>/dev/null | grep -q '^- ' && FLAG="⚠ NEEDS YOU · "
[ "${STATE:-}" != "done" ] && FLAG="${FLAG}⏱ unfinished (${STATE:-?}) · "
git commit -q -m "${FLAG}iteration $STAMP: ${SUMMARY:-no progress entry written}" || echo "nothing to commit" >> "$LOG"
PUSHED=0
for wait in 0 2 4 8 16; do  # retry with backoff on network errors
  sleep $wait
  git pull -q --rebase origin main >> "$LOG" 2>&1 || { git rebase --abort 2>/dev/null; echo "pull failed" >> "$LOG"; }
  git push -q origin main >> "$LOG" 2>&1 && { PUSHED=1; break; }
done
[ $PUSHED = 1 ] && echo "pushed" >> "$LOG" || echo "push failed after retries (hourly sync will retry)" >> "$LOG"
find logs -name 'run-*.log' -mtime +30 -delete 2>/dev/null
