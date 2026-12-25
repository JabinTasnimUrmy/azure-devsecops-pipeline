#!/usr/bin/env bash
set -euo pipefail

target="$1"
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"

kubectl kustomize "$root/environments/$target" \
  | sed -e "s|REGISTRY|$ACR_NAME.azurecr.io|g" -e "s|BUILD_TAG|$TAG|g" > "$work/release.yaml"

cd "$work"
bash "$root/scripts/aks-run.sh" \
  "kubectl apply -f release.yaml && kubectl rollout status deployment/devsecops-service -n $target --timeout=180s" \
  --file release.yaml

health=$(bash "$root/scripts/aks-run.sh" \
  "kubectl get --raw /api/v1/namespaces/$target/services/devsecops-service:80/proxy/health")
echo "$health"

echo "$health" | grep -q "\"environment\":\"$target\""
echo "$health" | grep -q "\"version\":\"build-$TAG\""
echo "Release $TAG is healthy in $target"
