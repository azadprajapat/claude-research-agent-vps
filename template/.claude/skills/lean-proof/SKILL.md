---
name: lean-proof
description: Machine-check the core of a new mathematical claim in Lean 4 with Mathlib (proofs/ project, prebuilt Mathlib cache), within the memory and time limits of a small VPS. Use only for claims that passed the novelty check as new and that the paper relies on.
---

# Lean 4 + Mathlib checks

Project: `proofs/` (see `proofs/README.md`). Toolchain via elan (`~/.elan/bin`), Mathlib from the prebuilt cache.

## When
Only for a claim with verdict `new` in `literature/known-results.md` that the paper relies on. Known results are cited,
not re-checked. Routine scalar facts: sympy (`[symbolic]`) is enough.

## How
1. Reduce the claim to its **scalar / algebraic core** (operator statements → statements about eigenvalues, polynomials,
   inequalities on reals). Write that reduction in the note; the Lean file checks only the core.
2. Create `proofs/Proofs/<Name>.lean`. Docstring: which note and which claim number it checks, and what the reduction is.
3. **Import only the modules you need** (e.g. `import Mathlib.Analysis.SpecialFunctions.Pow.Real`), never `import Mathlib`
   (too slow and too much RAM). Find names with `exact?`, `apply?`, `#check`, or by grepping
   `proofs/.lake/packages/mathlib/Mathlib/`.
4. Check: `cd proofs && timeout 900 lake env lean Proofs/<Name>.lean`. No output + exit 0 = passed. Typical: 1–3 min,
   ~1 GB RAM.
5. No `sorry` / `admit` / new `axiom` in a file you cite as `[lean]`. If you cannot finish, leave the `sorry`, label the
   claim `[proved]` (paper proof) not `[lean]`, and say what is missing.
6. Add `import Proofs.<Name>` to `proofs/Proofs.lean`.
7. **Never** run `lake update` or build Mathlib from source (hours, runs out of memory). If `.lake/` is broken:
   `cd proofs && lake exe cache get`.
