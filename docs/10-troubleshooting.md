# 10. Troubleshooting

| Symptom | Look at | Fix |
|---|---|---|
| Nothing happens | `~/work/<name>/logs/skipped.log` | "nothing pending" → open a `goal` issue or put a direction in `HANDOFF.md`. Force one run: `FORCE=1 ./run-agent.sh` |
| "usage too high" / BLOCKED | `/var/log/claude-usage-gate.log` | wait, or raise the limit: `CLAUDE_USAGE_MAX=80` in `run-agent.sh` |
| "usage unknown" | same log | run `claude` once to refresh the login. If the usage endpoint changed, set `USAGE_UNKNOWN_OK=1` before the gate call in `run-agent.sh`, or remove the gate block |
| "failed to start session" | `logs/run-*.log` | run `claude` by hand in the workspace: login expired? folder not trusted yet? Claude Code too old for `--bg` → `claude update` |
| Run ends "unfinished (timeout)" | `transcripts/<run>.md` | normal now and then; the next run continues from HANDOFF. Often: raise `MAX_MIN` |
| "dead (api-error …)" twice | `logs/run-*.log` | network/API trouble; the next scheduled run picks it up |
| Push failed | `logs/run-*.log` | deploy key missing write access; `ssh -T git@github-<name>` should greet you. `sync.sh` retries hourly |
| Issues not read / not created | run `has_pending.sh` by hand | token expired or lacks *Issues: read and write* on this repo; replace `~/.config/github/agent-token` |
| Remote Control not visible in the app | `systemctl status claude-rc-<name>`, `tmux attach -t rc-<name>` | log in again with `claude`; restart: `systemctl restart claude-rc-<name>`. Needs a subscription login, not an API key |
| Lean check runs out of memory | `free -m`, `dmesg` | targeted imports only; add swap; don't run Lean in two agents at once |
| `lake` not found in cron | `run-agent.sh` PATH line | must contain `$HOME/.elan/bin` |
| Disk full | `df -h`, `du -sh ~/work/*/proofs/.lake ~/.cache` | delete old `logs/`, `~/.cache/pip`; one Mathlib cache per project |

Useful commands:

```bash
crontab -l                                   # schedule
ls -t ~/work/research/logs | head              # latest logs
claude agents                                # background sessions on this machine
claude stop <id>                             # stop one
tail -n 20 /var/log/claude-usage-gate.log
```
