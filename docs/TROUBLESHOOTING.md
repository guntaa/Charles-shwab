# Troubleshooting scenario: pods stuck in ImagePullBackOff

## Symptom

After the first deployment, all `web-a` and `web-b` pods remained unready. `kubectl get pods -n assessment` reported `ImagePullBackOff`, and `kubectl describe pod` showed that the image could not be found or downloaded from Artifact Registry.

## Investigation

1. Checked the rendered Deployment image:

   ```bash
   kubectl --context gke-primary -n assessment get deploy web-a \
     -o jsonpath='{.spec.template.spec.containers[0].image}'
   ```

2. Listed the target Artifact Registry repository and image tags with `gcloud artifacts docker images list`.
3. Verified the node service account from the node-pool configuration.
4. Reviewed pod events and determined there were two separate configuration risks: unreplaced `PROJECT_ID`/`REGION` placeholders, and missing `roles/artifactregistry.reader` on the custom node service account.

## Root cause

The initial manifest was applied directly rather than through `scripts/deploy.sh`, so the image placeholder was never replaced. In an early infrastructure revision, the dedicated node service account also lacked Artifact Registry read access.

## Resolution

- Added `roles/artifactregistry.reader` to the node service account in Terraform.
- Standardized image substitution in `scripts/deploy.sh` for both cluster overlays.
- Reapplied Terraform, redeployed, and watched the rollouts.

## Validation

```bash
kubectl --context gke-primary -n assessment rollout status deploy/web-a
kubectl --context gke-primary -n assessment get pods
kubectl --context gke-primary -n assessment get events --sort-by=.lastTimestamp
```

Both Deployments reached `Available=True`, all four pods became Ready, and the health endpoint returned HTTP 200. The prevention is automated validation of rendered images plus least-privilege IAM in code.
