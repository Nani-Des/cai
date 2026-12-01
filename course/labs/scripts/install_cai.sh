#!/usr/bin/env bash
# Installs CAI (cai-framework, public PyPI) plus the Linux tools its agents use.
# Run inside Ubuntu 24.04 on WSL, from the course folder:
#     bash labs/scripts/install_cai.sh               # CAI + tools
#     bash labs/scripts/install_cai.sh --with-docker # also install Docker Engine in WSL
set -euo pipefail

COURSE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# The venv MUST live inside the course folder: CAI calls load_dotenv() without arguments,
# which searches for .env upward from the *installed package* location, not from your
# current directory. With the venv at <course>/cai_env, <course>/.env is always found.
VENV="${CAI_VENV:-$COURSE_DIR/cai_env}"
CONSTRAINTS="$COURSE_DIR/labs/scripts/constraints.txt"
WITH_DOCKER=0
[[ "${1:-}" == "--with-docker" ]] && WITH_DOCKER=1

step() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
ok()   { printf '    \033[32m[ok]\033[0m %s\n' "$*"; }
warn() { printf '    \033[33m[!]\033[0m  %s\n' "$*"; }

if ! grep -qi microsoft /proc/version 2>/dev/null; then
  warn "This does not look like WSL. Continuing anyway (any Ubuntu/Debian works)."
fi

step "Installing system packages (sudo password needed)"
sudo apt-get update -y
sudo apt-get install -y \
  git curl wget jq unzip ca-certificates build-essential \
  python3 python3-pip python3-venv python3-dev binutils \
  nmap netcat-openbsd dnsutils whois iputils-ping net-tools \
  nikto gobuster sqlmap whatweb exiftool binwalk file xxd \
  || warn "Some optional security tools failed to install; CAI will still work."
ok "System packages installed"

# CAI 0.5.10 pins dependencies that target Python 3.12. Ubuntu 24.04 ships 3.12,
# but Ubuntu 26.04 (the current `wsl --install` default) ships 3.14. In that case
# we use `uv` to download a private Python 3.12 — no system changes needed.
step "Creating Python 3.12 virtual environment at $VENV"
if [[ ! -d "$VENV" ]]; then
  if command -v python3.12 >/dev/null 2>&1; then
    python3.12 -m venv "$VENV"
    ok "Using system $(python3.12 --version)"
  else
    warn "System Python is $(python3 --version 2>&1); fetching Python 3.12 with uv"
    if ! command -v uv >/dev/null 2>&1; then
      curl -LsSf https://astral.sh/uv/install.sh | sh
      export PATH="$HOME/.local/bin:$PATH"
    fi
    uv venv --python 3.12 --seed "$VENV"
  fi
fi
# shellcheck disable=SC1091
source "$VENV/bin/activate"
python -m pip install --upgrade pip wheel >/dev/null
ok "venv ready: $(python --version)"

step "Installing cai-framework from PyPI (takes a few minutes)"
# -c constraints.txt pins mcp/pydantic to versions that work (see the file for the why).
pip install cai-framework -c "$CONSTRAINTS"
ok "Installed: $(pip show cai-framework | awk '/^Version/{print $2}')"

step "Installing extras used by the course labs"
pip install python-dotenv mcp -c "$CONSTRAINTS" >/dev/null || warn "Could not install mcp; Module 10 needs it."
ok "Extras installed"

step "Smoke test: can CAI's REPL modules import?"
if python -c "import cai.cli" >/dev/null 2>&1; then
  ok "cai imports cleanly"
else
  warn "cai failed to import. Run: python -c 'import cai.cli'  and see TROUBLESHOOTING.md"
fi

step "Creating course .env"
if [[ -f "$COURSE_DIR/.env" ]]; then
  ok ".env already exists — leaving it alone"
else
  cp "$COURSE_DIR/env.template" "$COURSE_DIR/.env"
  chmod 600 "$COURSE_DIR/.env"
  ok "Created $COURSE_DIR/.env from env.template — EDIT IT to add your model + key"
fi

if [[ $WITH_DOCKER -eq 1 ]]; then
  step "Installing Docker Engine inside WSL"
  if command -v docker >/dev/null 2>&1; then
    ok "docker already installed"
  else
    curl -fsSL https://get.docker.com | sudo sh
    sudo usermod -aG docker "$USER"
    warn "Close and reopen the Ubuntu window (or run 'newgrp docker') so 'docker' works without sudo."
  fi
  if ! pgrep -x dockerd >/dev/null; then
    sudo service docker start || warn "Start docker with: sudo service docker start"
  fi
fi

step "Adding a convenience alias"
if ! grep -q "alias cai-course=" "$HOME/.bashrc"; then
  echo "alias cai-course='source $VENV/bin/activate && cd $COURSE_DIR'" >> "$HOME/.bashrc"
  ok "Added 'cai-course' alias to ~/.bashrc (activates venv + cd to course)"
fi

cat <<EOF

Done. Next:
  1. nano $COURSE_DIR/.env          # set CAI_MODEL and your API key (see Module 03)
  2. source ~/.bashrc && cai-course
  3. bash labs/scripts/check_env.sh
  4. cai                            # always launch from the course folder so .env is loaded
EOF
