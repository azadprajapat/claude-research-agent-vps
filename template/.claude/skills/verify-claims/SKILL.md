---
name: verify-claims
description: Adversarial self-review and research-integrity check of new claims before they are recorded as established in RESEARCH.md or written into the paper. Keeps every claim within what the evidence supports and labels how it is known. Use at the end of every iteration on its main new results.
---

# Verify claims (and keep them honest)

## A. Evidence ladder — every claim carries exactly one label
| Label | Meaning | Minimum evidence |
|---|---|---|
| `[paper]` | Stated in a source | Source opened this run, location (version, Thm/Eq./page) cited |
| `[known]` | Standard result | Cited source, row in `literature/known-results.md` |
| `[proved]` | Our proof, complete and checked | Full proof in a note + independent check (B) passed |
| `[derived]` | Our derivation, heuristic steps allowed | Steps shown, approximations named |
| `[numerical]` | Observed in our simulations | Reproducible script, parameters, seeds, error bars or convergence check |
| `[conjecture]` | Believed, not shown | Stated reason |
| `[VERIFY]` | Unchecked | — |
Add `[lean]` / `[symbolic]` when machine-checked. Never upgrade a label without the evidence.

## B. Independent check of each main new claim
1. State it precisely (assumptions, regime, constants, which version of the cited paper).
2. Check it by a *different* route than the one that produced it: alternative derivation, limiting/special cases,
   dimensional analysis, sympy/numeric spot check; for numerics a different seed/size/step and an analytic limit; for
   paper claims re-open the source at the cited location.
3. Try to break it: counterexample, edge cases, hidden assumptions.
4. Novelty: the claim has a row in `literature/known-results.md`. A `known` claim is never presented as ours.
5. Machine check: Lean only if the verdict is `new` and the paper relies on it (`lean-proof`).
6. Verdict: `PASS` · `FAIL` (fix the note, record what was wrong) · `UNRESOLVED` (stays `[VERIFY]`, goes to Open problems).

## C. Integrity rules for wording
- Compare like with like: same precision, model, noise, cost metric; state the baseline explicitly.
- No "advantage", "speedup", "outperforms", "optimal", "first" unless the comparison is complete and the claim is
  `[proved]` or `[numerical]` within a stated regime. Otherwise write "in this model / for these parameters".
- Never infer concrete savings from big-O, or asymptotics from small numerics.
- Distinguish "X shows" from "we derive" from "we conjecture" in every paragraph.

## D. Output
In the report, "Verification outcome": one line per claim —
`<claim> — <label> — PASS/FAIL/UNRESOLVED — <evidence in one line>`. Only PASS claims enter `RESEARCH.md` → Established.
