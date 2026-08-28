#!/usr/bin/env bash
set -euo pipefail
for context in gke-primary gke-secondary; do
  if kubectl config get-contexts -o name | grep -qx "${context}"; then
    echo "=== ${context} ==="
    kubectl --context "${context}" get nodes
    kubectl --context "${context}" -n assessment get deploy,pods,svc,hpa,pdb,podmonitoring
    kubectl --context "${context}" -n assessment wait --for=condition=available deploy/web-a deploy/web-b --timeout=5m
  fi
done
