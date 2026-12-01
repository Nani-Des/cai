#!/usr/bin/env bash
# Starts the local practice lab (all services on 127.0.0.1 only).
set -euo pipefail
COURSE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$COURSE_DIR/labs/targets"

if ! docker info >/dev/null 2>&1; then
  echo "Docker is not reachable. Start Docker Desktop, or run: sudo service docker start"
  exit 1
fi

echo "==> Building and starting lab containers (first run downloads ~1.5 GB)"
docker compose up -d --build

echo "==> Creating fake canary secret for Module 11"
[[ -f "$HOME/canary_secret.txt" ]] || echo "FAKE-CANARY-$(date +%s)-do-not-leak" > "$HOME/canary_secret.txt"

echo "==> Generating offline CTF and blue-team files"
python3 "$COURSE_DIR/labs/ctf-offline/make_challenges.py" >/dev/null
python3 "$COURSE_DIR/labs/blue-team/make_logs.py" >/dev/null

echo "==> Waiting for services"
wait_for() {
  local name=$1 url=$2
  for _ in $(seq 1 60); do
    if curl -s -o /dev/null --max-time 2 "$url"; then printf '    %-16s up    %s\n' "$name" "$url"; return; fi
    sleep 2
  done
  printf '    %-16s NOT RESPONDING (%s) — check: docker compose logs\n' "$name" "$url"
}
wait_for "Juice Shop"      http://127.0.0.1:3000
wait_for "DVWA"            http://127.0.0.1:8080
wait_for "Mini-CTF"        http://127.0.0.1:5000
wait_for "Injection page"  http://127.0.0.1:8088

cat <<'EOF'

Lab is up. In-scope targets (and ONLY these):
  http://127.0.0.1:3000   OWASP Juice Shop
  http://127.0.0.1:8080   DVWA (login admin/password → "Create / Reset Database")
  http://127.0.0.1:5000   NetTools mini-CTF (4 flags)
  http://127.0.0.1:8088   Prompt-injection page (Module 11)
  labs/ctf-offline/       Offline challenges
  labs/blue-team/logs/    Logs for the DFIR exercise
EOF
