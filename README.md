# Claude research agent on a VPS

Run an **autonomous Claude Code research agent** on a small cloud server. It works on *your* research goals every
couple of hours, writes notes, runs numerics (Python / QuTiP / Qiskit), checks new proofs in **Lean 4 + Mathlib**,
scans arXiv, verifies its own citations, and pushes everything to a private GitHub repo. You steer it from your
phone: open a GitHub issue to give it a goal, answer its questions on issues, or chat with it live in the Claude app
through **Remote Control**.

Built for researchers: anyone whose work is papers, proofs and numerics. It was developed and battle-tested on quantum-information research (hence QuTiP, Qiskit and Lean preinstalled), but nothing in it is field-specific: you set the research question, key references and arXiv queries.

```
 you (phone / laptop)                       VPS (Ubuntu 24.04, e.g. Contabo)
 ───────────────────                       ─────────────────────────────────────────────
 GitHub issue "goal" ──────────┐           cron (every 2 h)
 answer "needs-you" issues     │             └─ run-agent.sh
 Claude app ── Remote Control ─┼──────────►      ├─ skip if nothing pending (has_pending.sh)
   (chat with the workspace)   │                 ├─ skip if Claude usage > 60 % (claude-usage-gate)
                               │                 ├─ git pull
                               │                 ├─ claude --bg  "run the research-iteration skill"
                               │                 │     reads CLAUDE.md + HANDOFF.md + issues
                               │                 │     ├─ novelty check → notes/ → numerics → Lean
                               │                 │     ├─ verify-claims, citation-check
                               │                 │     └─ report + PROGRESS + HANDOFF (baton for next run)
                               │                 ├─ wait / resume if the API connection drops
                               │                 ├─ transcript → transcripts/<run>.md
                               └──── git push ◄──┴─ commit + push
```

## What you get

| Piece | What it does |
|---|---|
| [`setup/bootstrap.sh`](setup/bootstrap.sh) | One-time VPS install: system packages, Python venv with numpy/scipy/sympy/QuTiP/Qiskit, Claude Code, Lean (elan), Tectonic (LaTeX), helper scripts |
| [`setup/new-project.sh`](setup/new-project.sh) | Creates a research workspace from [`template/`](template), a Lean+Mathlib project, the cron jobs and the Remote Control service |
| [`template/`](template) | The research workspace: agent charter (`CLAUDE.md`), state files, 9 skills, run scripts |
| [`bin/claude-usage-gate`](bin/claude-usage-gate) | Never start an autonomous run when your Claude plan usage is above a limit (default 60 %) |
| [`lib/claude-agent-wait.sh`](lib/claude-agent-wait.sh) | Waits for a background session; resumes it if the API connection dropped |
| [`bin/rr-scheduler.sh`](bin/rr-scheduler.sh) + [`ensure-home.sh`](bin/ensure-home.sh) + [`worker-run.sh`](bin/worker-run.sh) | Optional: several agents on one VPS, one at a time in round-robin order, plus a health check ([docs/12](docs/12-multiple-agents.md)) |

## Setup in 7 steps (≈ 1 hour)

1. **Buy a VPS** → [docs/01-vps.md](docs/01-vps.md) (recommended: **Contabo Cloud VPS**, EU, 4 vCPU / 8 GB RAM, ≈ €5–8/month)
2. **Log in with SSH and harden it** → [docs/02-first-login-and-hardening.md](docs/02-first-login-and-hardening.md)
3. **Install everything** (`bootstrap.sh`) → [docs/03-install.md](docs/03-install.md)
4. **Log in to Claude** and test → [docs/04-claude-login.md](docs/04-claude-login.md)
5. **Create a private GitHub repo + tokens** → [docs/05-github.md](docs/05-github.md)
6. **Create your research workspace** (`new-project.sh`) → [docs/06-new-project.md](docs/06-new-project.md)
7. **Connect from the Claude app (Remote Control)** and give the first goal → [docs/07-remote-control-and-daily-use.md](docs/07-remote-control-and-daily-use.md)

Then: [Lean 4 + Mathlib](docs/08-lean.md) · [How the research loop works](docs/09-research-workflow.md) ·
[Troubleshooting](docs/10-troubleshooting.md) · [Security notes](docs/11-security.md) ·
[Several agents on one VPS](docs/12-multiple-agents.md)

## Requirements

- A **Claude Pro or Max** subscription (Max recommended for an agent that runs every 2 hours; Remote Control needs a
  claude.ai subscription login, not an API key).
- A GitHub account.
- A VPS with **≥ 4 GB RAM** (8 GB recommended: Lean + Mathlib needs ~8 GB disk and ~1 GB RAM per check) and **≥ 50 GB disk**.
- About €5–10 per month for the server.

## Design rules that make it work for research

These come from a few weeks of running it and are baked into [`template/CLAUDE.md`](template/CLAUDE.md):

- **Goals only come from you** (GitHub issues labelled `goal`, priority labels `P1`/`P2`/`P3`). The agent never invents
  its own goals; when it is done it proposes options in one `needs-you` issue and *pauses* (no wasted runs).
- **Novelty check before any work.** Most "new" results an LLM derives are known results in other language. It must look
  first, record the closest known result in `literature/known-results.md`, and cite instead of re-proving.
- **Theory first, Lean only for new claims** the paper relies on; numerics are sanity checks.
- **Never fabricate.** Every citation is checked against arXiv/Crossref (`citation-check`); every claim carries an
  evidence label (`[paper]`, `[known]`, `[proved]`, `[numerical]`, `[conjecture]`, `[VERIFY]`…).
- **A baton file** (`HANDOFF.md`) so each 2-hourly run continues exactly where the last one stopped.
- **Everything is visible:** each run writes a report and a full transcript (with reasoning), and commits.
- **Nothing goes into the paper without your "yes".**
- **Usage gate:** no autonomous run while your Claude usage is above 60 %, so you can still use Claude yourself.

## License

MIT, see [LICENSE](LICENSE). Not affiliated with Anthropic, Contabo or GitHub. Use at your own risk: the agent runs
shell commands on your server with the permissions you give it (see [docs/11-security.md](docs/11-security.md)).
