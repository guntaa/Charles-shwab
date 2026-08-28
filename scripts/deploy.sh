#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project_id="${PROJECT_ID:-$(terraform -chdir="${repo_dir}/terraform" output -raw project_id)}"
region="${REGION:-$(terraform -chdir="${repo_dir}/terraform" output -raw primary_region)}"

gcloud container clusters get-credentials gke-primary --region "${region}" --project "${project_id}"
kubectl config rename-context "gke_${project_id}_${region}_gke-primary" gke-primary 2>/dev/null || true

render_and_apply() {
  local overlay="$1" context="$2"
  kubectl kustomize "${repo_dir}/kubernetes/overlays/${overlay}" \
    | sed "s/REGION/${region}/g; s/PROJECT_ID/${project_id}/g" \
    | kubectl --context "${context}" apply -f -
  kubectl --context "${context}" -n assessment rollout status deploy/web-a --timeout=10m
  kubectl --context "${context}" -n assessment rollout status deploy/web-b --timeout=10m
}

render_and_apply primary gke-primary

secondary_cluster="$(terraform -chdir="${repo_dir}/terraform" output -raw secondary_cluster_name 2>/dev/null || true)"
secondary_region="$(terraform -chdir="${repo_dir}/terraform" output -raw secondary_region)"
if [[ -n "${secondary_cluster}" && "${secondary_cluster}" != "null" ]]; then
  gcloud container clusters get-credentials gke-secondary --region "${secondary_region}" --project "${project_id}"
  kubectl config rename-context "gke_${project_id}_${secondary_region}_gke-secondary" gke-secondary 2>/dev/null || true
  render_and_apply secondary gke-secondary
fi
