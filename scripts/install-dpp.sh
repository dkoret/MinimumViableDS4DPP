#!/usr/bin/env bash
# Installs the DPP dataspace demo on a local KinD cluster (build → cluster → deploy → seed).
# Usage (from repo root):
#   ./scripts/install-dpp.sh
# Optional:
#   CLUSTER_NAME=mvd ./scripts/install-dpp.sh
#   SKIP_BUILD=1 ./scripts/install-dpp.sh          # reuse existing docker images
#   SKIP_CLUSTER=1 ./scripts/install-dpp.sh        # reuse existing KinD cluster

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

CLUSTER_NAME="${CLUSTER_NAME:-mvd}"
NAMESPACE="${NAMESPACE:-mvd}"
SKIP_BUILD="${SKIP_BUILD:-0}"
SKIP_CLUSTER="${SKIP_CLUSTER:-0}"

need() {
  command -v "$1" >/dev/null 2>&1 || { echo "Missing dependency: $1"; exit 1; }
}

echo "==> Checking tools"
need docker
need kind
need kubectl
need terraform
need java
need newman
need jq
need curl

if [[ "$SKIP_BUILD" != "1" ]]; then
  echo "==> Building runtime images (Gradle + dockerize)"
  ./gradlew build -x test
  ./gradlew -Ppersistence=true dockerize
else
  echo "==> SKIP_BUILD=1 — using existing images"
fi

if [[ "$SKIP_CLUSTER" != "1" ]]; then
  if kind get clusters 2>/dev/null | grep -qx "$CLUSTER_NAME"; then
    echo "==> KinD cluster '$CLUSTER_NAME' already exists"
  else
    echo "==> Creating KinD cluster '$CLUSTER_NAME'"
    kind create cluster -n "$CLUSTER_NAME" --config deployment/kind.config.yaml
  fi
else
  echo "==> SKIP_CLUSTER=1 — using existing cluster"
fi

echo "==> Loading images into KinD"
kind load docker-image \
  controlplane:latest \
  dataplane:latest \
  identity-hub:latest \
  catalog-server:latest \
  issuerservice:latest \
  -n "$CLUSTER_NAME"

echo "==> Ensuring ingress-nginx"
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=180s

echo "==> Terraform apply"
cd "$ROOT/deployment"
terraform init -input=false
terraform apply -input=false -auto-approve
cd "$ROOT"

echo "==> Waiting for core pods in namespace $NAMESPACE"
kubectl -n "$NAMESPACE" wait --for=condition=Ready pod --all --timeout=300s || true
sleep 15

echo "==> Seeding dataspace (assets, policies, IdentityHub participants)"
bash "$ROOT/scripts/seed-dpp.sh"

cat <<EOF

========================================
 DPP dataspace is up
========================================
 Dashboard:  http://127.0.0.1/dashboard/
 Management: http://127.0.0.1/<participant>/cp/api/management
   participants: consumer | provider-qna | manufacturer | refurbisher
 API key:    password

 Postman:    deployment/postman/MVD.postman_collection.json
 Env:        deployment/postman/MVD K8S.postman_environment.json
 Folder:     "DPP Demo Flow" or "Seed"

 Docs:       README-DPP.md
========================================
EOF