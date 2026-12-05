# 6. Create your research workspace

As the user that runs the agent (root, or `agent`):

```bash
bash ~/claude-research-agent-vps/setup/new-project.sh
```

It asks:

| Question | Example |
|---|---|
| Short name | `research` (folder `~/work/research`, Remote Control name, lock files) |
| GitHub repo | `yourname/my-research` |
| Your first name | `Sam` (the agent writes "for Sam", "Sam's approval") |
| Research question | `Which error-mitigation method gives the best accuracy per circuit run for variational ground-state energies?` |
| Time zone | `Europe/Berlin` |
| Run every N hours | `2` (use 3–6 on a Pro plan) |
| Model | `claude-opus-5-5` |

Then it: shows the deploy key (add it, press Enter) → clones the repo to `~/work/<name>` → fills in the template →
creates `proofs/` with **Lean 4 + Mathlib** (downloads the prebuilt Mathlib cache, ~5 GB, 5–15 min) → asks for the
token → creates the labels → first commit + push → installs the cron jobs → starts the Remote Control service.

## After the script

1. **Trust the folder once** (Claude Code asks the first time it runs in a new folder; scheduled runs can't answer):
   ```bash
   cd ~/work/research && claude      # accept "trust this folder", then /exit
   ```
2. **Personalise `CLAUDE.md`** — this matters most for quality:
   - "Key references": your 3–10 core papers with arXiv IDs (the novelty check starts there);
   - the baselines every comparison must include;
   - anything you never want (closed directions, methods you distrust).
   Also edit `literature/arxiv-queries.txt` (your field's search terms) and the five roles in
   `.claude/skills/research-council/SKILL.md`.
3. **First goal:** on GitHub, open an issue with labels `goal` and `P1`. Write it like a task for a strong collaborator:
   the question, why it matters, what "done" looks like, any papers to start from. Example:
   > **Title:** Noise floor of method X vs coherent baseline Y
   > Derive the steady-state error of X under depolarising noise of strength p per step, compare with Y at the same
   > precision and cost metric (T-count). Done = a proposition with proof in notes/, a table for p = 1e-3…1e-6, and a
   > verdict paragraph.
4. **Test a run now** instead of waiting for cron:
   ```bash
   FORCE=1 ~/work/research/run-agent.sh &
   tail -f ~/work/research/logs/run-*.log
   ```
   A run takes 30–90 minutes. Afterwards you get a commit with `reports/<run>.md`, `transcripts/<run>.md`, an updated
   `HANDOFF.md` and `PROGRESS.md`.

## Schedule

```bash
crontab -l
# CRON_TZ=Europe/Berlin
# 0 */2 * * * /root/work/research/run-agent.sh    <- every 2 h, skips itself when nothing is pending
# 30 * * * * /root/work/research/tools/sync.sh    <- hourly: commits edits you made via Remote Control chats
```

Several agents on one VPS? Run `new-project.sh` again with another name and repo, then edit `crontab -e` so they start at
different minutes (e.g. `:00`, `:20`, `:40`). Each has its own lock file.

Next: [7. Remote Control and daily use](07-remote-control-and-daily-use.md)
