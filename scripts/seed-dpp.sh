#!/usr/bin/env bash
# Seeds DPP assets/policies on provider-qna and IdentityHub participant contexts.
# Usage (from repo root, cluster already running):
#   ./scripts/seed-dpp.sh

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

need() {
  command -v "$1" >/dev/null 2>&1 || { echo "Missing dependency: $1"; exit 1; }
}

need newman
need curl
need jq

echo "==> Waiting briefly for Management APIs"
for i in 1 2 3 4 5 6 7 8 9 10; do
  if curl -sf -H "x-api-key: password" \
    "http://127.0.0.1/provider-qna/cp/api/management/v3/assets/request" \
    -H "Content-Type: application/json" -d '{}' >/dev/null 2>&1; then
    break
  fi
  echo "    … waiting ($i/10)"
  sleep 6
done

echo "==> Running seed-k8s.sh (Seed folder + IdentityHub participants + issuer)"
bash ./seed-k8s.sh

echo "==> Seed finished"
echo "    Assets/policies: provider-qna"
echo "    Demo folder: Postman → DPP Demo Flow"
echo "    Dashboard:   http://127.0.0.1/dashboard/"