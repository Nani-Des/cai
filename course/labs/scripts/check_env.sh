#!/usr/bin/env bash
# Pre-flight check for the CAI course. Run from anywhere:
#     bash labs/scripts/check_env.sh
COURSE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
VENV="${CAI_VENV:-$COURSE_DIR/cai_env}"
pass=0; fail=0
ok()   { printf '  \033[32mPASS\033[0m %s\n' "$*"; pass=$((pass+1)); }
bad()  { printf '  \033[31mFAIL\033[0m %s\n' "$*"; fail=$((fail+1)); }
info() { printf '  \033[33mINFO\033[0m %s\n' "$*"; }

echo "CAI course environment check"
echo "----------------------------"

grep -qi microsoft /proc/version && ok "Running in WSL ($(uname -r))" || info "Not WSL (fine on native Linux)"

[[ -x "$VENV/bin/python" ]] && ok "venv found at $VENV" || bad "venv missing — run labs/scripts/install_cai.sh"
# shellcheck disable=SC1091
[[ -f "$VENV/bin/activate" ]] && source "$VENV/bin/activate"

pyv=$(python -c 'import sys;print("%d.%d"%sys.version_info[:2])' 2>/dev/null)
case "$pyv" in 3.1[0-9]) ok "Python $pyv";; *) bad "Python $pyv (need 3.10+; 3.12 recommended)";; esac

ver=$(pip show cai-framework 2>/dev/null | awk '/^Version/{print $2}')
[[ -n "$ver" ]] && ok "cai-framework $ver installed" || bad "cai-framework not installed"
command -v cai >/dev/null && ok "'cai' command on PATH" || bad "'cai' not on PATH (activate the venv)"
python -c "import cai.sdk.agents" 2>/dev/null && ok "Python SDK imports (cai.sdk.agents)" || bad "cannot import cai.sdk.agents"
python -c "import cai.cli" 2>/dev/null && ok "CAI REPL imports (cai.cli)" || bad "cai.cli import fails — reinstall with: pip install -c labs/scripts/constraints.txt cai-framework (see TROUBLESHOOTING.md)"

for t in nmap curl nc; do
  command -v $t >/dev/null && ok "tool: $t" || bad "tool missing: $t"
done

if [[ -f "$COURSE_DIR/.env" ]]; then
  ok ".env present"
  set -a; # shellcheck disable=SC1091
  source "$COURSE_DIR/.env" 2>/dev/null; set +a
  [[ -n "${CAI_MODEL:-}" && "$CAI_MODEL" != "alias1" ]] && ok "CAI_MODEL=$CAI_MODEL" || bad "CAI_MODEL unset or alias1 — set a provider model in .env"
  [[ -n "${OPENAI_API_KEY:-}" ]] && ok "OPENAI_API_KEY is non-empty (required, even as placeholder)" || bad "OPENAI_API_KEY empty — set it to sk-1234 at least"
  case "${CAI_MODEL:-}" in
    openai/*|gpt-*) [[ "$OPENAI_API_KEY" != "sk-1234" ]] && ok "OpenAI key set" || bad "Using OpenAI model but key is placeholder";;
    claude*|anthropic/*) [[ -n "${ANTHROPIC_API_KEY:-}" ]] && ok "Anthropic key set" || bad "ANTHROPIC_API_KEY empty";;
    openrouter/*) [[ -n "${OPENROUTER_API_KEY:-}" ]] && ok "OpenRouter key set" || bad "OPENROUTER_API_KEY empty";;
    deepseek/*) [[ -n "${DEEPSEEK_API_KEY:-}" ]] && ok "DeepSeek key set" || bad "DEEPSEEK_API_KEY empty";;
    ollama/*)
      base="${OLLAMA_API_BASE:-http://localhost:11434/v1}"
      curl -s --max-time 3 "${base%/v1}/api/tags" >/dev/null && ok "Ollama reachable at $base" || bad "Ollama not reachable at $base";;
  esac
else
  bad ".env missing — cp env.template .env and edit it"
fi

if command -v docker >/dev/null; then
  docker info >/dev/null 2>&1 && ok "Docker daemon reachable" || bad "Docker installed but daemon not reachable (start Docker Desktop or: sudo service docker start)"
else
  bad "Docker not installed (needed from Module 05)"
fi

echo "----------------------------"
echo "  $pass passed, $fail failed"
[[ $fail -eq 0 ]] && echo "  Ready for class." || echo "  Fix the FAIL lines (see TROUBLESHOOTING.md)."
exit $fail
