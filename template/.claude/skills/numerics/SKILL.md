---
name: numerics
description: Conventions and procedure for writing reproducible numerical experiments in this repository with numpy/scipy/sympy, QuTiP 5 and Qiskit 2.x on a small VPS - scripts, seeds, self-tests, data and figures. Use whenever an iteration writes or runs simulation or numerical code.
---

# Numerics in this repo

Interpreter: `{{HOME}}/work/venv/bin/python` (numpy, scipy, sympy, mpmath, matplotlib, pandas, networkx, qutip 5, qiskit 2.x).
Check the machine with `nproc` and `free -m`; other agents may share it. Budget per script ≤ 10 min, ≤ ~1–2 GB RAM.
Quantum rough limits on 8 GB: dense density matrices ≤ 11–12 qubits; superoperators scale as 4^n (avoid above ~6 qubits);
statevectors up to ~22–24 qubits; sparse `eigsh` for exact ground states beyond ~12 qubits.

## Structure of every script (`results/code/G<n>_<name>.py`)
- `argparse` for all parameters; a `--quick` mode that runs in < 30 s.
- `rng = np.random.default_rng(seed)`; never the global RNG.
- Output: `results/data/G<n>_<name>_<params>.json` (parameters, `git rev-parse HEAD`, runtime, results) and optional
  `results/figures/G<n>_<name>.png` (matplotlib `Agg` backend).
- A `self_test()` that checks invariants before the main computation (e.g. trace = 1, Hermiticity, positivity, Kraus
  completeness, agreement with exact diagonalisation / a closed form on a tiny instance).
- Print a one-line summary at the end; record the exact command and the summary in the note.
- Long runs: `timeout 900 python ...` and run them in the background with output to `results/data/<name>.log`.

## Conventions (state them in every note)
Qubit ordering (Qiskit is little-endian), rotation conventions ($R_P(\theta)=e^{-i\theta P/2}$), Hamiltonian normalisation,
units. Ground truth by exact diagonalisation whenever the size allows.

## Tools — when to use which
- **numpy/scipy (default):** explicit matrices, Kraus maps, ODEs, optimisation, sparse eigensolvers.
- **sympy / mpmath:** symbolic checks of derivations (`[symbolic]`), high-precision numerics.
- **QuTiP 5:** Lindblad master equations (`mesolve`), steady states, trajectories (`mcsolve`).
- **Qiskit 2.x:** circuit construction and gate counting (`transpile`, `count_ops`), `qiskit.quantum_info` for checks.
  Qiskit 2.x removed `execute` and the old `Aer` import path; do not rely on IBM hardware or Runtime.
- Need another package? Install it into the venv (`{{HOME}}/work/venv/bin/pip install <pkg>`) and say so in the report.

## Honesty
Small-size numerics never establish asymptotic scaling ("consistent with … for n ≤ 10"). Report error bars / seeds /
convergence checks. Negative results get the same care as positive ones.
