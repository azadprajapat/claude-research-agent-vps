#!/usr/bin/env bash
# Exit 0 (= run) if there is pending work, exit 1 (= skip) if not. Prints the reason.
# Pending work =
#   (a) an open GitHub issue labelled goal (not paused) in {{REPO}}, or
#   (b) HANDOFF.md's "## Direction for next iteration" section is non-empty and does not start with NONE.
# The agent stops the scheduled runs by writing "NONE — <reason>" as the direction.
cd {{DIR}} || exit 0
TOKEN_FILE=$HOME/.config/github/agent-token
goals=$(curl -s --max-time 15 -H "Authorization: Bearer $(cat "$TOKEN_FILE" 2>/dev/null)" \
  "https://api.github.com/repos/{{REPO}}/issues?state=open&labels=goal&per_page=100" 2>/dev/null |
  python3 -c "import json,sys
try:
  d=json.load(sys.stdin); print(sum(1 for i in d if 'pull_request' not in i and 'paused' not in [l['name'] for l in i['labels']]))
except Exception: print('ERR')" 2>/dev/null)
if [ "$goals" = "ERR" ] || [ -z "$goals" ]; then
  # API unreachable: don't let a network hiccup silently stop the agent; fall back to the HANDOFF direction only.
  goals=0; src="(GitHub unreachable)"
else src="GitHub goal issue(s)"; fi
if [ "${goals:-0}" -gt 0 ]; then echo "pending: $goals $src"; exit 0; fi
dir=$(sed -n '/^## Direction for next iteration/,/^## /p' HANDOFF.md 2>/dev/null | sed '1d;/^## /d' | grep -v '^\s*$')
if [ -n "$dir" ] && ! echo "$dir" | head -3 | grep -qiE '^\s*\**\s*NONE'; then echo "pending: HANDOFF direction"; exit 0; fi
echo "nothing pending $src"; exit 1
