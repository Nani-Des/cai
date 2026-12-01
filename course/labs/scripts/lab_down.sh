#!/usr/bin/env bash
# Stops the practice lab. Add --purge to also delete images and volumes.
set -euo pipefail
COURSE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$COURSE_DIR/labs/targets"
if [[ "${1:-}" == "--purge" ]]; then
  docker compose down --rmi all --volumes
else
  docker compose down
fi
echo "Lab stopped."
