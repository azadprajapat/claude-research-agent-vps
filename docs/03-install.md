# 3. Install everything

On the VPS:

```bash
apt -y install git
git clone <URL of this repository> ~/claude-research-agent-vps
sudo bash ~/claude-research-agent-vps/setup/bootstrap.sh          # for root
# or, for the 'agent' user from step 2: clone as agent, then as root run
# bash /home/agent/claude-research-agent-vps/setup/bootstrap.sh agent
```

It takes 5–10 minutes and installs:

| What | Where | Used for |
|---|---|---|
| git, curl, jq, tmux, cron, poppler-utils (`pdftotext`), build tools | system | basics; `pdftotext` lets the agent read arXiv PDFs |
| Python venv: numpy, scipy, sympy, mpmath, matplotlib, pandas, networkx, **QuTiP 5**, **Qiskit 2.x** | `~/work/venv` | numerics (edit `bootstrap.sh` to add cvxpy, quimb, openfermion, pennylane, jax …) |
| **Claude Code** (native installer) | `~/.local/bin/claude` | the agent |
| **elan** (Lean version manager) | `~/.elan` | Lean 4; Mathlib is downloaded per project in step 6 |
| **Tectonic** | `~/.local/bin/tectonic` | compiles `paper/main.tex` to PDF without a full TeX Live |
| `claude-usage-gate`, `claude-agent-wait.sh` | `/usr/local/bin`, `/usr/local/lib` | usage limit check; wait/resume of background sessions |

Afterwards, log out and in again (or `source ~/.bashrc`) so `claude`, `lake` and the venv are on your `PATH`.

Check:

```bash
claude --version
lake --version        # prints after the first toolchain download
~/work/venv/bin/python -c "import qutip, qiskit; print(qutip.__version__, qiskit.__version__)"
```

Next: [4. Log in to Claude](04-claude-login.md)
