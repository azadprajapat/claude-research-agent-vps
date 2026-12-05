# 7. Connect from the Claude app (Remote Control) and daily use

## Remote Control

`new-project.sh` installs a small systemd service, `claude-rc-<name>`, that keeps
`claude remote-control --name <name> --spawn=same-dir` running inside tmux on the VPS. It connects **outwards** to your
Claude account, so no ports are opened. In the **Claude app** (phone, desktop or claude.ai) open **Code** and pick the
environment named `<name>`: every new chat there is a Claude Code session *inside your research workspace on the VPS*,
with the same files, skills and `CLAUDE.md`.

Check it:

```bash
systemctl status claude-rc-research
tmux attach -t rc-research        # look at it; detach with Ctrl-b then d
```

If you are not root, the script printed the `sudo install ... && systemctl enable --now` line to run once.

## What to say in a chat (CLAUDE.md has a section for this)

| You say | It does |
|---|---|
| "Status?" | last progress lines, latest report, open questions, unread reports — short, phone-friendly |
| "Why did it do X in the last run?" | reads `transcripts/<run>.md` (includes its reasoning) |
| "What is it doing now?" | reads the newest `logs/` file |
| "Mark all read" | updates `READING.md` |
| "New goal: …" | opens a GitHub issue with labels `goal` + priority |
| "File this meeting summary: …" | writes `meetings/YYYY-MM-DD-….md` (the agent reads the newest every run) |
| "Compile the paper" | runs Tectonic on `paper/main.tex` |
| "Run an iteration now" | starts `run-agent.sh` in the background |

Edits you make in chats are committed by the hourly `sync.sh`.

## Daily loop

1. **Morning:** GitHub notifications / commits starting with **⚠ NEEDS YOU** → answer on the issue and add the label
   `responded`.
2. **Read** the reports listed in `READING.md` (or ask "status?").
3. **Steer:** new goals as issues; scope changes as comments on the goal issue (the agent treats your comments as
   instructions); standing rules in `INBOX.md`.
4. **Paper:** results go into `paper/main.tex` only after you answer "yes" to a paper candidate.

When there is no open `goal` issue the agent writes `NONE` in `HANDOFF.md` and stops running — it costs nothing while you
think.

Next: [8. Lean 4 + Mathlib](08-lean.md) · [9. How the research loop works](09-research-workflow.md)
