# proofs/ — Lean 4 + Mathlib machine checks

Claims are proved on paper in `notes/`; their scalar/algebraic cores are checked here. A claim checked here is labelled `[lean]`.

- Created by `new-project.sh` with `lake +leanprover-community/mathlib4:lean-toolchain new proofs math`.
  Mathlib comes from the prebuilt cache (`.lake/`, several GB, git-ignored). If `.lake/` is missing: `lake exe cache get`.
  **Never build Mathlib from source on the VPS.**
- Check one file: `cd proofs && timeout 900 lake env lean Proofs/<File>.lean`. No output and exit 0 means it passed.
- Rules: import only the Mathlib modules you need (never `import Mathlib`). No `sorry` / `admit` in a file cited as `[lean]`.
  Each file's docstring names the note and theorem numbers it checks. Add new files to `Proofs.lean`.
- Policy: Lean only for claims that passed the novelty check as `new` and that the paper relies on.
