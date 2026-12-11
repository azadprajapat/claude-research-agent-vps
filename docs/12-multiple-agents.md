# 12. Several agents on one VPS (round-robin)

`new-project.sh` gives each workspace its own cron line (`0 */2 * * * .../run-agent.sh`). With two or more agents on one
small VPS those runs overlap: two Claude sessions plus numerics or Lean at the same time can run out of memory, and they
spend your usage quota in bursts. The round-robin scheduler runs the agents **one at a time, in a fixed order, with a
buffer between turns**.

## How it works

| Piece | What it does |
|---|---|
| [`bin/rr-scheduler.sh`](../bin/rr-scheduler.sh) | Cron runs it every 5 min. If the buffer since the last turn has passed and no turn is running (lock `/tmp/rr-agent.lock`), it runs the next agent's script and waits for it. Then it moves to the next slot. |
| [`bin/ensure-home.sh`](../bin/ensure-home.sh) | Health check every 15 min and after reboot: seeds the state file, restarts a stopped `claude-rc*` Remote Control service, warns when the scheduler has been silent for 3 h. |
| [`bin/worker-run.sh`](../bin/worker-run.sh) | Run one agent now, by label, with optional overrides. Waits for a running turn instead of overlapping it. |
| `~/agents.conf` | Turn order: `<slot> <label> <max_min> <command>`. Example: [`setup/agents.conf.example`](../setup/agents.conf.example). |
| `~/.rr-state` | `<next_slot> <last_turn_end_epoch>`, written by the scheduler. |
| `~/logs/rr-scheduler.log` | Who ran when, and why a tick was skipped. |

Each agent's own `run-agent.sh` is unchanged: it still checks for pending work and the usage gate, so a turn whose agent
has nothing to do (or is over the usage limit) ends in seconds and the next agent's turn follows after the buffer.

One full cycle with three agents of up to 60 min each and a 15 min buffer is at most 3 × (60 + 15) = 3.75 h.

## Install

```bash
sudo install -m 755 bin/rr-scheduler.sh bin/ensure-home.sh bin/worker-run.sh /usr/local/bin/
cp setup/agents.conf.example ~/agents.conf && nano ~/agents.conf   # one line per workspace
```

Replace the per-workspace run lines in your crontab (keep the hourly `sync.sh` lines):

```bash
crontab -l | grep -v '/run-agent.sh' > /tmp/cron.new
cat >> /tmp/cron.new <<'EOF'
*/5 * * * * /usr/local/bin/rr-scheduler.sh >/dev/null 2>&1
*/15 * * * * /usr/local/bin/ensure-home.sh >/dev/null 2>&1
@reboot sleep 30 && /usr/local/bin/ensure-home.sh >/dev/null 2>&1
EOF
crontab /tmp/cron.new && crontab -l
```

`ensure-home.sh` restarts Remote Control services with `systemctl`; as a non-root user that needs a sudoers rule for
`systemctl restart claude-rc-*`, or drop that part.

## Daily use

```bash
DRY=1 rr-scheduler.sh                        # whose turn is next, run nothing
tail -n 20 ~/logs/rr-scheduler.log           # who ran when
worker-run.sh research                       # run one agent now
CLAUDE_USAGE_MAX=80 worker-run.sh research   # raise the usage limit for this run
FORCE_USAGE=1 worker-run.sh research         # skip the usage gate
FORCE=1 worker-run.sh research               # run even if nothing is pending
```

Settings (environment variables, defaults in brackets): `RR_CONF` [`~/agents.conf`], `RR_STATE` [`~/.rr-state`],
`RR_LOGDIR` [`~/logs`], `RR_BUFFER_MIN` [15], `RR_LOCK` [`/tmp/rr-agent.lock`].

## Notes

- Agents that should not share the queue (e.g. a once-a-day job) keep their own cron line.
- A turn longer than `max_min` + 5 min is killed. Agents' own `MAX_MIN` should be a bit below `max_min`, so they can
  commit and push before that.
- Turn order is the order of the lines; the slot number is a label for you. To skip an agent for a while, comment out its line.
