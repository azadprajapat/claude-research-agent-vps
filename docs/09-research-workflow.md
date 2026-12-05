# 9. How the research loop works

## One run

```
cron ──► run-agent.sh
          ├─ lock (one run at a time) ─ git pull
          ├─ has_pending.sh: open `goal` issue?  or HANDOFF direction ≠ NONE?   ── no ──► skip (logs/skipped.log)
          ├─ claude-usage-gate: 5-h and 7-day usage ≤ 60 %?                      ── no ──► skip
          ├─ ≥ 600 MB RAM free?                                                  ── no ──► wait ≤ 20 min, then skip
          ├─ stop the previous run's session (frees RAM)
          ├─ claude --bg "Scheduled research iteration … run the research-iteration skill"
          │     └─ research-iteration skill:
          │          1 orient: issue-loop, INBOX, NEEDS-YOU, newest meeting, HANDOFF, last 2 reports
          │          2 arxiv-scan if ≥ 20 h old
          │          3 choose the step for the top goal  →  3a novelty check (known-results.md)
          │          4 work: notes/, numerics, Lean, paper reading
          │          5 verify-claims (+ citation-check)
          │          6 report, RESEARCH, DIRECTIONS, HANDOFF (direction for next run), PROGRESS, comment on the issue
          ├─ wait_session: poll; resume up to 2× if the API connection dropped; give up after MAX_MIN (90)
          ├─ transcript.py → transcripts/<run>.md   ·   track_reading.py → READING.md
          └─ git commit ("⚠ NEEDS YOU · iteration …" if it has a question) ─ push (with retries)
```

The agent itself **may not** commit or push; the script does. That keeps history clean and lets you see exactly what one
run changed.

## Files that carry memory between runs

| File | Role |
|---|---|
| `HANDOFF.md` | the baton: current state + a precise direction for the next run (or `NONE` → runs pause) |
| `PROGRESS.md` | one line per run |
| `reports/<run>.md` | full report of one run |
| `RESEARCH.md` | what is established (only verified claims), open problems, negative results |
| `literature/known-results.md` | the novelty register — stops the agent from "discovering" known results again |
| `DIRECTIONS.md` | per-goal working notes and candidate follow-ups |
| `INBOX.md` | your standing rules |
| `meetings/` | your supervision meeting summaries; newest = current guidance |

## Weekly review

Once a week the run is a review instead: a **research council** (five independent referee perspectives + chair's
verdict) on the week's main result and on the plan, plus an **idea pipeline** that proposes ≤ 2 candidate goals for
you to accept or reject.

## Lessons that are built in

- Without the novelty check, much of what an agent "proves" turns out to be known results in different language. The check
  is cheap; doing it first saves days.
- Without "goals only from you", the agent drifts into interesting-but-irrelevant side quests.
- Small numerics never establish scaling; comparisons must be against the best baseline, not against its own variants.
- Long runs sometimes lose the API connection; `claude-agent-wait.sh` resumes them, and the next run finishes what is left.
- Phone-first: you read short reports and answer issues; the heavy reading is optional.

## Adapting it to non-research agents

The same runner works for other long-running projects (e.g. a website or a market-research agent on the same VPS). Replace the `research-iteration` skill with your own procedure, change the allow-list in `run-agent.sh`, and give
each agent its own cron minute and lock file.
