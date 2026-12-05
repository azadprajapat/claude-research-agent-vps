# Inbox — standing instructions from {{OWNER}} to the agent

**Goals are GitHub issues** (label `goal`, priority `P1`/`P2`/`P3`) in {{REPO}}. No open `goal` issue (and `NONE` in
HANDOFF) pauses the scheduled runs. This file holds instructions that apply to every run.

## Standing instructions (never move to Done)
- **Theory first, novelty first.** Before any proof, Lean or simulation: a quick novelty check (CLAUDE.md standard 2).
  If something is already proven, cite it, add one row to `literature/known-results.md`, and move on.
- **Lean 4 + Mathlib only for new claims the paper relies on.** Routine facts: citation or sympy (`[symbolic]`).
- **Negative results are results;** record them.
- **Questions for {{OWNER}} also go to GitHub as issues** (label `needs-you`), see the `issue-loop` skill.
<!-- Add your own, dated, e.g.:
- **2026-12-01 — Closed lines.** Do not work on X any more.
- **2026-12-01 — Method.** Always compare against baseline Y. -->

## Done
