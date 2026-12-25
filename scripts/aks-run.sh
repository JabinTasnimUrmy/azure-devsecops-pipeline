#!/usr/bin/env bash
set -euo pipefail

command="$1"
shift

result=$(az aks command invoke \
  --resource-group "$RESOURCE_GROUP" \
  --name "$CLUSTER_NAME" \
  --command "$command" \
  "$@" \
  --output json)

echo "$result" | jq -r '.logs // ""'
exit "$(echo "$result" | jq -r '.exitCode // 1')"
