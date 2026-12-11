#!/usr/bin/env bash
# ensure-home.sh: health check / restart guard. Cron runs it every 15 min and once after reboot.
# 1. Seeds the round-robin state file if it is missing.
# 2. Restarts any Claude Remote Control service (claude-rc*.service) that is not running.
# 3. Warns when the scheduler log has been silent for 3 h (cron broken?).
set -u

STATE_FILE=${RR_STATE:-$HOME/.rr-state}
LOGDIR=${RR_LOGDIR:-$HOME/logs}
LOG=$LOGDIR/ensure-home.log
mkdir -p "$LOGDIR"
say() { echo "$(date -Is) $*" >> "$LOG"; }

[ -f "$STATE_FILE" ] || { echo "1 0" > "$STATE_FILE"; say "seeded $STATE_FILE"; }

for unit in $(systemctl list-unit-files 'claude-rc*.service' --no-legend 2>/dev/null | awk '$2=="enabled"{print $1}'); do
  systemctl is-active --quiet "$unit" && continue
  say "$unit not active, restarting"
  systemctl restart "$unit" || say "restart of $unit failed"
done

RR_LOG=$LOGDIR/rr-scheduler.log
if [ -f "$RR_LOG" ] && [ $(( $(date +%s) - $(stat -c %Y "$RR_LOG") )) -gt 10800 ]; then
  say "WARN: rr-scheduler.log silent for over 3 h; check cron"
fi
