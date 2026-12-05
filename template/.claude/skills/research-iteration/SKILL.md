---
name: research-iteration
description: The procedure for one scheduled iteration of the research agent - read state, run the issue loop, decide the iteration type, scan literature if due, do one substantial research step, verify, record, and hand off a direction to the next iteration. Use at the start of every scheduled run.
---

# One research iteration

Budget: about 50–70 minutes. Aim for one *substantial* step forward.

## 0. Decide the iteration type
Run `date` first.
- **Weekly review** — if the last weekly review in `reviews/` is ≥ 7 days old (or none exists and ≥ 5 iterations have run).
  → do section W instead of sections 3–4.
- **Research iteration** — otherwise (the normal case).

## 1. Orient (≤ 5 min)
1. Run the `issue-loop` skill: read open `goal` issues (priority `P1` first), new comments from {{OWNER}}, answers on
   `needs-you` issues. Anything from {{OWNER}} takes priority.
2. Read `INBOX.md` (standing instructions), `NEEDS-YOU.md` and the newest file in `meetings/`.
3. Read `HANDOFF.md` (especially "Direction for next iteration"), `DIRECTIONS.md`, skim `RESEARCH.md`.
4. Read the last 2 reports in `reports/` so you do not redo work.

## 2. Literature scan (only if due)
If "Last scan" in `literature/watch.md` is ≥ 20 h old (or "never"), run `arxiv-scan` (≤ 15 min). Relevance-3 papers:
read with `paper-reading` now if they affect the current direction, otherwise note them.

## 3. Choose the work (research iteration)
Work only on {{OWNER}}'s active goal (open issue labelled `goal`, highest priority first) and the HANDOFF direction that
serves it. **Never start a goal of your own:** if the goal is done or blocked, propose follow-ups as candidates (scored in
`DIRECTIONS.md`) in ONE `needs-you` issue and in `NEEDS-YOU.md`, write `NONE — <reason>` as the direction, and finish.
Every step names the programme question it serves and the `paper/main.tex` section it feeds (CLAUDE.md standard 5).

### 3a. Quick novelty check (mandatory before any proof, Lean or simulation; ≤ 10 min, no literature audits)
1. State the claim you are about to work on precisely.
2. Is it already proven? Check the key references in `CLAUDE.md`, standard textbooks, `literature/known-results.md`,
   `literature/watch.md`, and one or two targeted searches. If yes: open it, cite the location, and use it.
3. Record the row in `literature/known-results.md` (claim → closest known result → verdict → decision).
4. `known` / `known in other language` → cite it, do not re-prove it; move on to what is not known. `new` / `unclear` →
   proceed, and flag it for {{OWNER}}'s sign-off before calling it a contribution.

Then pick a concrete, finishable step:
- derive / prove / disprove a specific claim that passed the check;
- design and run a numerical experiment that tests a hypothesis (`numerics`);
- read one key paper in depth (`paper-reading`) and extract exactly what the programme needs;
- machine-check a new claim's core in Lean (`lean-proof`);
- write a result **that {{OWNER}} approved** (NEEDS-YOU → "Paper candidates", answered "yes") into `paper/main.tex`.

## 4. Do the research (most of the time)
- Work in `notes/G<n>-<topic>.md` (G-number = goal issue number); keep a dated "Iteration log" at the bottom of each note.
- Numerics follow `numerics`; Lean follows `lean-proof`.
- Label every claim per the evidence ladder in `verify-claims`.
- Write down surprises and side ideas in `ideas/pipeline.md` as `new` entries — do not chase them now.

## 5. Verify
Run `verify-claims` on the main new claims, and `citation-check` if citations were added or changed.
Only PASS claims enter `RESEARCH.md` → Established.

## W. Weekly review iteration (instead of 3–4)
1. Collect the week: `PROGRESS.md`, this week's reports, `RESEARCH.md` changes.
2. Run `research-council` on (a) the week's most important result and (b) the current direction plan.
3. Run `idea-pipeline`: score new ideas, propose ≤ 2 as candidates in `DIRECTIONS.md` and in one `needs-you` issue
   ({{OWNER}} activates them), reject/park the rest with reasons.
4. Propose (do not write) paper material: important positive PASS results that survived the council go to
   NEEDS-YOU → "Paper candidates".
5. Write `reports/weekly/YYYY-Www.md`: what was learned, what changed in the plan, top 3 directions, anything to look at.

## 6. Record and hand off (≤ 10 min, never skip)
**Paper rule.** The single central write-up is `paper/main.tex` (bibliography `literature/references.bib`). Nothing enters
it without {{OWNER}}'s approval. When {{OWNER}} answered "yes" under a candidate, write it in the next iteration (statement,
proof or appendix, Lean file if any, verified citations), then move the bullet to "Answered" with the date.
1. `DIRECTIONS.md`: update status/evidence of the active goal. Comment progress on the goal issue (prefixed, see
   `issue-loop`); close it with a summary when done.
2. `RESEARCH.md`: update "Established" (PASS only), "Open problems", "Negative results", "Key formulas".
3. `reports/<run-id>.md` with sections: **Iteration type · Goal · What was done · Results (labelled) · Verification
   outcome · Citations checked · Sources opened (links) · Files changed · Problems/blockers · Questions for {{OWNER}}
   (only if genuinely needed) · Direction for next iteration**.
4. `HANDOFF.md`: rewrite "Current state" and "Direction for next iteration" — specific: what to do, which files, what
   "done" looks like, and the first concrete step. Append one line to "Iteration history" (newest first).
5. `NEEDS-YOU.md`: only if you genuinely need {{OWNER}} (decision, judgement, access, a result to check before building
   on it): add an item under "Open" and open a `needs-you` issue (`issue-loop`). Keep working on other things meanwhile.
6. `PROGRESS.md`: add at the top
   `- <YYYY-MM-DD HH:MM> – <G<n> | weekly> <short title> – <advanced | result | negative | blocked | review> – reports/<run-id>.md`
Do not commit or push: the run script does that.
