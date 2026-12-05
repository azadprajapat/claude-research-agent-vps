---
name: research-council
description: Referee-style council review of a result, a draft section, or a research decision - five independent expert perspectives, then a chair's verdict with concrete actions. Use in the weekly review, before proposing a result as a paper candidate, and when choosing between competing directions.
---

# Research council

Review the target (a result, note, paper section, or decision) from five perspectives. Write each review
**independently** (ideally as five separate subagents that do not see each other's text). Be specific: cite file, line, equation.

1. **Domain theorist** — correctness of definitions, theorems and proofs; whether the assumptions of cited results hold.
2. **Practitioner / implementation realist** — would this survive contact with real hardware, data or experiments?
   Hidden costs, unrealistic models, constants.
3. **Skeptic** — is the comparison fair (same precision, baseline, cost metric)? Is anything overclaimed? Is it already
   known (in other language)?
4. **Numerics referee** — reproducibility, sizes, finite-size effects, seeds, error bars, convergence; do the plots
   support the conclusion?
5. **Programme strategist** — does this move the central question forward? Is there a cheaper decisive experiment?
   What should be dropped?

<!-- Tailor the five roles to your field in this file, e.g. "open-systems theorist", "fault-tolerance architect". -->

Each reviewer gives: main concern(s), severity (fatal / major / minor), and one concrete fix.

**Chair's verdict:** accept / revise / reject, the 3 most important actions (each mapped to a goal or a fix in a file),
and any change to priorities. Save as `reviews/YYYY-MM-DD-<target>.md` and apply the actions: fixes go into the notes;
new work goes into `DIRECTIONS.md` as candidates; downgraded claims get their label changed in `RESEARCH.md`.
