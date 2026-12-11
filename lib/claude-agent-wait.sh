# Shared by the scheduled agent runners. Source it, then call wait_session.
# Needs: CLAUDE (binary), CFLAGS (array: the same flags the session was started with), LOG, MAX_MIN, ID (short bg id).
# Sets: ID (may change after a resume), STATE ("done" when the turn finished normally; otherwise why it did not).
# Returns 0 when the session finished normally, 1 when it died, stalled or timed out.
#
# Why: a background session whose API connection drops mid-turn ("API Error: Connection lost") goes to state
# "blocked" and never finishes. Without this the runner would wait the full MAX_MIN. Now a dead session is detected
# within ~30 s and resumed (same conversation) up to RESUME_MAX times; a session blocked for STALL_MIN without an
# API error (e.g. a stuck prompt) is treated the same way.

RESUME_MAX=${RESUME_MAX:-2}
STALL_MIN=${STALL_MIN:-10}
IDLE_MIN=${IDLE_MIN:-15}   # turn ended (status idle) but state never said done: count as finished after this long
RESUME_MSG=${RESUME_MSG:-"The runner noticed your previous turn stopped (API connection error or stall). Continue this scheduled run from exactly where you stopped: check git status and what is already done, finish the task in progress, then do the end-of-run steps from CLAUDE.md. Don't redo work that is already finished."}

_caw_field() {  # _caw_field <short-id> <field>
  "$CLAUDE" agents --json </dev/null 2>/dev/null | python3 -c "
import json,sys
for a in json.load(sys.stdin):
    if a.get('id')=='$1': print(a.get('$2','')); break" 2>/dev/null
}

_caw_last_text() {  # last assistant text in a transcript file
  python3 - "$1" <<'EOF' 2>/dev/null
import json, sys
last = ''
for line in open(sys.argv[1], encoding='utf-8', errors='replace'):
    try: j = json.loads(line)
    except Exception: continue
    m = j.get('message') or {}
    if m.get('role') != 'assistant': continue
    for c in m.get('content') or []:
        if isinstance(c, dict) and c.get('type') == 'text': last = c.get('text', '')
print(last[:200].replace('\n', ' '))
EOF
}

_caw_turn_ended() {  # prints "yes" if the transcript's last turn finished normally (turn_duration after the last assistant message, no API error)
  python3 - "$1" <<'EOF2' 2>/dev/null
import json, sys
ended = False; last = ''
for line in open(sys.argv[1], encoding='utf-8', errors='replace'):
    try: j = json.loads(line)
    except Exception: continue
    m = j.get('message') or {}
    if m.get('role') == 'assistant':
        ended = False
        for c in m.get('content') or []:
            if isinstance(c, dict) and c.get('type') == 'text': last = c.get('text', '')
    elif j.get('type') == 'system' and j.get('subtype') == 'turn_duration':
        ended = True
print('yes' if ended and not last.startswith('API Error') else 'no')
EOF2
}

wait_session() {
  local deadline=$(( $(date +%s) + MAX_MIN * 60 )) resumes=0 blocked_since=0 idle_since=0 status now sid tf last reason out new
  STATE=""
  while [ "$(date +%s)" -lt "$deadline" ]; do
    sleep 15
    STATE=$(_caw_field "$ID" state)
    [ "$STATE" = "done" ] && return 0
    [ -z "$STATE" ] && { STATE="done"; echo "session retired/ended" >> "$LOG"; return 0; }
    now=$(date +%s)
    status=$(_caw_field "$ID" status)
    if [ "$status" = "idle" ] && [ "$STATE" != "blocked" ]; then
      [ "$idle_since" = 0 ] && idle_since=$now
      if [ $(( now - idle_since )) -ge $(( IDLE_MIN * 60 )) ]; then
        echo "$(date +%H:%M) session $ID idle ${IDLE_MIN} min (state '$STATE'): counting as finished" >> "$LOG"; STATE="done"; return 0
      fi
    else idle_since=0; fi
    if [ "$STATE" != "blocked" ]; then blocked_since=0; continue; fi
    [ "$blocked_since" = 0 ] && blocked_since=$now
    sid=$(_caw_field "$ID" sessionId)
    tf=$(ls ~/.claude/projects/*/"$sid".jsonl 2>/dev/null | head -1)
    last=""; [ -n "$tf" ] && last=$(_caw_last_text "$tf")
    reason=""
    case "$last" in "API Error"*) reason="api-error: ${last:0:80}";; esac
    if [ -z "$reason" ] && [ -n "$tf" ] && [ "$(_caw_turn_ended "$tf")" = yes ]; then
      echo "$(date +%H:%M) session $ID blocked but its turn ended normally: counting as finished" >> "$LOG"; STATE="done"; return 0
    fi
    [ -z "$reason" ] && [ $(( now - blocked_since )) -ge $(( STALL_MIN * 60 )) ] && reason="stalled ${STALL_MIN} min (blocked)"
    [ -z "$reason" ] && continue
    "$CLAUDE" stop "$ID" </dev/null >/dev/null 2>&1
    if [ "$resumes" -ge "$RESUME_MAX" ] || [ $(( deadline - now )) -lt 900 ] || [ -z "$sid" ]; then
      STATE="dead ($reason)"; echo "$(date +%H:%M) session $ID $STATE, giving up after $resumes resume(s)" >> "$LOG"; return 1
    fi
    resumes=$(( resumes + 1 ))
    echo "$(date +%H:%M) session $ID $reason; resuming ($resumes/$RESUME_MAX) in $(( 60 * resumes )) s" >> "$LOG"
    sleep $(( 60 * resumes ))
    out=$("$CLAUDE" "$RESUME_MSG" --bg --resume "$sid" "${CFLAGS[@]}" </dev/null 2>&1)
    new=$(echo "$out" | grep -oE 'backgrounded · [0-9a-f]+' | awk '{print $3}')
    if [ -z "$new" ]; then
      echo "$out" | tail -3 >> "$LOG"; STATE="dead (resume failed)"; echo "resume failed" >> "$LOG"; return 1
    fi
    ID=$new; blocked_since=0; idle_since=0
    [ -f logs/sessions.txt ] && echo "$ID" >> logs/sessions.txt
    echo "$(date +%H:%M) resumed as $ID" >> "$LOG"
  done
  STATE="timeout (${MAX_MIN} min)"; "$CLAUDE" stop "$ID" </dev/null >/dev/null 2>&1; return 1
}
