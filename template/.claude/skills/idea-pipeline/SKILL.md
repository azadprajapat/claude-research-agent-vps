---
name: idea-pipeline
description: Generate, score and select research hypotheses, turning observations, failed checks and new papers into testable directions that the owner can activate. Use in the weekly review iteration, or when an iteration ends with a surprising result.
---

# Idea pipeline: observation → hypothesis → test

Keep `ideas/pipeline.md` with one entry per idea:

```
### I-<nn>: <one-line hypothesis>   (status: new | scored | proposed → G<n> | parked | rejected)
- Origin: <iteration / paper / numerical observation>
- Precise statement: <what would be true; in which regime>
- Why it might hold / why it might fail
- Cheapest decisive test: <derivation, small simulation, or a specific paper section>
- Score: novelty _/3 · impact on the programme question _/3 · feasibility on this VPS _/3 · cost (iterations) _
```

## Generating ideas (pick 2–3 lenses)
- **Stress the assumptions:** which assumption of the main results breaks first in realistic settings?
- **Transfer:** a technique from a neighbouring paper applied to our object.
- **Invert a result:** if a bound is loose, what example makes it tight? If numerics beat the bound, why?
- **Cost accounting:** which single parameter dominates the cost, and can it be removed?
- **Compare fairly:** what is the strongest baseline we have not compared against yet?

## Selecting
Run the novelty check first. Propose at most 2 ideas per week as candidates in `DIRECTIONS.md` and in one `needs-you`
issue (never as `goal` issues). Only {{OWNER}} activates them. Prefer high impact × feasibility and a cheap falsifying
test. Record rejected ideas and why — they prevent loops.
