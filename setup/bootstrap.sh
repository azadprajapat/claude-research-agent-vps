#!/usr/bin/env bash
# One-time VPS setup for the Claude research agent. Run as root on Ubuntu 22.04/24.04:
#
#   sudo bash setup/bootstrap.sh            # installs for root
#   sudo bash setup/bootstrap.sh agent      # installs for the user "agent"
#
# Installs: system packages, Python venv (~/work/venv) with numpy/scipy/sympy/matplotlib/QuTiP/Qiskit,
# Claude Code (~/.local/bin/claude), Lean 4 via elan (~/.elan), Tectonic (LaTeX, ~/.local/bin/tectonic),
# and the shared helpers /usr/local/bin/claude-usage-gate and /usr/local/lib/claude-agent-wait.sh.
# Safe to re-run.
set -euo pipefail

[ "$(id -u)" = 0 ] || { echo "Run as root (sudo bash $0 [user])"; exit 1; }
U=${1:-${SUDO_USER:-root}}
id "$U" >/dev/null 2>&1 || { echo "User $U does not exist"; exit 1; }
UHOME=$(getent passwd "$U" | cut -d: -f6)
HERE=$(cd "$(dirname "$0")/.." && pwd)
as_user() { sudo -u "$U" -H bash -lc "$1"; }

echo "==> 1/6 System packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q git curl wget jq ca-certificates build-essential cron tmux htop unzip \
  python3 python3-venv python3-pip python3-dev poppler-utils sqlite3 time
systemctl enable --now cron >/dev/null 2>&1 || true

echo "==> 2/6 Python venv with scientific + quantum packages ($UHOME/work/venv)"
as_user "mkdir -p ~/work && [ -x ~/work/venv/bin/python ] || python3 -m venv ~/work/venv"
as_user "~/work/venv/bin/pip install -q --upgrade pip wheel"
as_user "~/work/venv/bin/pip install -q numpy scipy sympy mpmath matplotlib pandas networkx qutip qiskit"
# Optional extras, uncomment what your field needs:
# as_user "~/work/venv/bin/pip install -q cvxpy quimb openfermion pennylane jax"

echo "==> 3/6 Claude Code (native installer -> ~/.local/bin/claude)"
as_user "command -v ~/.local/bin/claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash"
as_user "grep -q '.local/bin' ~/.bashrc || echo 'export PATH=\"\$HOME/.local/bin:\$HOME/.elan/bin:\$HOME/work/venv/bin:\$PATH\"' >> ~/.bashrc"

echo "==> 4/6 Lean 4 toolchain manager (elan); Mathlib is fetched per project by new-project.sh"
as_user "[ -x ~/.elan/bin/elan ] || (curl -sSfL https://elan.lean-lang.org/elan-init.sh | sh -s -- -y --default-toolchain none)"

echo "==> 5/6 Tectonic (self-contained LaTeX for paper/main.tex)"
as_user "[ -x ~/.local/bin/tectonic ] || (mkdir -p ~/.local/bin && cd ~/.local/bin && curl --proto '=https' --tlsv1.2 -fsSL https://drop-sh.fullyjustified.net | sh)"

echo "==> 6/6 Shared helpers"
install -m 755 "$HERE/bin/claude-usage-gate" /usr/local/bin/claude-usage-gate
install -m 644 "$HERE/lib/claude-agent-wait.sh" /usr/local/lib/claude-agent-wait.sh
touch /var/log/claude-usage-gate.log && chown "$U" /var/log/claude-usage-gate.log

echo
as_user "~/.local/bin/claude --version; ~/.elan/bin/elan --version; ~/.local/bin/tectonic --version | head -1; ~/work/venv/bin/python -c 'import numpy,scipy,qutip,qiskit;print(\"numpy\",numpy.__version__,\"qutip\",qutip.__version__,\"qiskit\",qiskit.__version__)'"
cat <<EOF

Done. Next steps (as $U):
  1. Log in to Claude:         claude          (then /login, see docs/04-claude-login.md)
  2. Create the GitHub repo + token (docs/05-github.md)
  3. Create the workspace:     bash $HERE/setup/new-project.sh   (docs/06-new-project.md)
EOF
