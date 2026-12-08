#!/usr/bin/env bash
set -euo pipefail
BAD=$(grep -rl "package:http" lib/ | grep -vE "^lib/core/api/|_repository\.dart$" || true)
if [ -n "$BAD" ]; then
  echo "Layer violation — package:http imported outside core/api and repositories:"
  echo "$BAD"
  exit 1
fi