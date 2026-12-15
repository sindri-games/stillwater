#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for path in tests/*.steps; do
  echo "Testing $path"
  "${1:-sindri}" play run --size 1280x720 --steps "$(tr '\n' ' ' < "$path")"
done
