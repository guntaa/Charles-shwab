#!/usr/bin/env bash
set -euo pipefail
endpoint="${1:?Usage: $0 http://endpoint}"
requests="${REQUESTS:-200}"
for i in $(seq 1 "${requests}"); do
  curl -fsS -o /dev/null "${endpoint}/" || true
  if (( i % 25 == 0 )); then echo "sent ${i}/${requests}"; fi
done
