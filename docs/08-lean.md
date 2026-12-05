# 8. Lean 4 + Mathlib

The agent can machine-check the core of new results in Lean 4 with Mathlib. `new-project.sh` sets it up; this page is
for doing it by hand or fixing it.

## Install (already done by the scripts)

```bash
# elan = Lean version manager (bootstrap.sh)
curl -sSfL https://elan.lean-lang.org/elan-init.sh | sh -s -- -y --default-toolchain none
source ~/.elan/env

# a Mathlib project inside the workspace (new-project.sh)
cd ~/work/research
lake +leanprover-community/mathlib4:lean-toolchain new proofs math
cd proofs
lake exe cache get        # downloads PREBUILT Mathlib (~5 GB). Never compile Mathlib yourself on a VPS.
lake build
```

## Check a file

```bash
cd ~/work/research/proofs
timeout 900 lake env lean Proofs/MyLemma.lean     # no output + exit 0 = proof accepted
```

With targeted imports (`import Mathlib.Analysis.SpecialFunctions.Pow.Real`, not `import Mathlib`) a check takes 1–3
minutes and about 1 GB RAM. `import Mathlib` needs several GB and is slow; the `lean-proof` skill forbids it.

## Policy the agent follows

- Lean only for claims that are **new** (passed the novelty check) and that the paper relies on.
- Reduce operator / analytic statements to their scalar or algebraic core; the note explains the reduction.
- No `sorry`/`admit` in a file cited as `[lean]`.
- Never `lake update` (it would pull a new Mathlib and trigger a rebuild). Upgrading Mathlib is something you do by hand
  when you want it: edit `lakefile.toml`/`lean-toolchain`, then `lake update && lake exe cache get`.

## Disk and RAM

`proofs/.lake` is ~5–8 GB and git-ignored. With 8 GB RAM + 4 GB swap one Lean check alongside the agent is fine; on a
4 GB machine let only one agent use Lean.

## Editing proofs yourself

Install VS Code + the **lean4** extension locally and clone your research repo, or use VS Code **Remote-SSH** into the VPS
and open `~/work/<name>/proofs`.
