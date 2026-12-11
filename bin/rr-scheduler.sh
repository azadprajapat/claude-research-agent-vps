#!/usr/bin/env bash
# rr-scheduler.sh: round-robin scheduler for several Claude agents on one VPS. Cron runs it every 5 min.
# Runs one agent at a time in the order of agents.conf, with a buffer between turns.
# State file: "<next_slot> <last_turn_end_epoch>".
#   DRY=1 rr-scheduler.sh   prints whose turn it is, runs nothing
set -u

CONF=${RR_CONF:-$HOME/agents.conf}
STATE_FILE=${RR_STATE:-$HOME/.rr-state}
LOGDIR=${RR_LOGDIR:-$HOME/logs}
LOG=$LOGDIR/rr-scheduler.log
BUFFER_MIN=${RR_BUFFER_MIN:-15}
LOCK=${RR_LOCK:-/tmp/rr-agent.lock}

mkdir -p "$LOGDIR"
say() { echo "$(date -Is) $*" | tee -a "$LOG"; }

# Slots from agents.conf: "<slot> <label> <max_min> <script...>"
mapfile -t SLOTS < <(grep -vE '^[[:space:]]*(#|$)' "$CONF")
TOTAL=${#SLOTS[@]}
[ "$TOTAL" -eq 0 ] && { say "no agents in $CONF"; exit 1; }

read -r NEXT LAST_END < <(cat "$STATE_FILE" 2>/dev/null || echo "1 0")
[[ "$NEXT" =~ ^[0-9]+$ ]] && [ "$NEXT" -ge 1 ] && [ "$NEXT" -le "$TOTAL" ] || NEXT=1
[[ "${LAST_END:-}" =~ ^[0-9]+$ ]] || LAST_END=0

WAIT=$(( LAST_END + BUFFER_MIN * 60 - $(date +%s) ))
if [ "$WAIT" -gt 0 ]; then
  say "buffer: $(( (WAIT + 59) / 60 ))m left before slot $NEXT"
  exit 0
fi

exec 9>"$LOCK"
flock -n 9 || { say "a turn is still running, skipping"; exit 0; }

read -r _ LABEL MAX_MIN SCRIPT <<<"${SLOTS[$((NEXT - 1))]}"

if [ "${DRY:-0}" = 1 ]; then
  say "DRY: next is slot $NEXT/$TOTAL ($LABEL, max ${MAX_MIN}m): $SCRIPT"
  exit 0
fi

say "START slot $NEXT ($LABEL, max ${MAX_MIN}m)"
mkdir -p "$LOGDIR/$LABEL"
# The agent's own script does the usage gate, pending check, session start and wait.
# 9>&- : the agent must not inherit the scheduler's lock.
timeout --kill-after=60 $(( MAX_MIN * 60 + 300 )) bash -c "$SCRIPT" >> "$LOGDIR/$LABEL/rr.log" 2>&1 9>&-
RC=$?
[ "$RC" = 124 ] && say "slot $NEXT ($LABEL) hit the time limit"

echo "$(( NEXT % TOTAL + 1 )) $(date +%s)" > "$STATE_FILE"
say "END slot $NEXT ($LABEL) exit $RC; next slot $(( NEXT % TOTAL + 1 )) after ${BUFFER_MIN}m"
