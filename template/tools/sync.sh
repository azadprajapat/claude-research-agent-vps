#!/usr/bin/env bash
# Hourly (cron): commit and push changes made from chats (Remote Control) when no iteration is running.
cd {{DIR}} || exit 1
exec 9>/tmp/{{NAME}}-agent.lock
flock -n 9 || exit 0
git pull -q --rebase origin main 2>/dev/null || git rebase --abort 2>/dev/null
git add -A
git diff --cached --quiet && exit 0
git commit -q -m "sync: changes from chat sessions $(date '+%Y-%m-%d %H:%M')"
git push -q origin main
