#!/usr/bin/env bash
# worker-run.sh: run one agent from agents.conf now, outside the round-robin.
#   worker-run.sh <label>
#   CLAUDE_USAGE_MAX=80 worker-run.sh <label>   raise the usage limit for this run
#   FORCE_USAGE=1 worker-run.sh <label>         skip the usage gate
#   FORCE=1 worker-run.sh <label>               run even when nothing is pending
# It takes the scheduler's lock, so it waits for a running turn instead of running alongside it.
set -u
CONF=${RR_CONF:-$HOME/agents.conf}
LOCK=${RR_LOCK:-/tmp/rr-agent.lock}

LABEL=${1:-}
SCRIPT=$(grep -vE '^[[:space:]]*(#|$)' "$CONF" | awk -v l="$LABEL" '$2==l { $1=$2=$3=""; sub(/^ +/, ""); print; exit }')
if [ -z "$LABEL" ] || [ -z "$SCRIPT" ]; then
  echo "usage: worker-run.sh <label>; labels in $CONF:"
  grep -vE '^[[:space:]]*(#|$)' "$CONF" | awk '{print "  " $2}'
  exit 1
fi

export CLAUDE_USAGE_MAX FORCE_USAGE FORCE
exec 9>"$LOCK"
flock -n 9 || { echo "a scheduled turn is running; waiting for it to finish..."; flock 9; }
bash -c "$SCRIPT" 9>&-
