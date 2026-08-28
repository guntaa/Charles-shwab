# Final evidence checklist

Create an `evidence/` folder locally. Do not commit credentials, access tokens, Terraform state, or sensitive project metadata.

## Working clusters and endpoint

- [ ] Screenshot `kubectl get nodes` for both contexts
- [ ] Screenshot `kubectl -n assessment get deploy,pods,svc,hpa`
- [ ] Capture `curl -i` output from Web A and Web B
- [ ] If public Ingress is used, capture its address and successful endpoint response

## Grafana

- [ ] Dashboard title and selected time range are visible
- [ ] Error-rate panel contains data
- [ ] Restart panel contains data or a clearly valid zero series
- [ ] p50/p95/p99 latency panel contains data
- [ ] CPU/memory panel contains both applications
- [ ] Export the final dashboard JSON

## BigQuery

- [ ] Show the dataset and sink-created tables
- [ ] Run error-rate query
- [ ] Run latency-percentile query
- [ ] Run top-errors query
- [ ] Save query text and visible results

## Documentation

- [ ] Replace placeholders in the README commands where appropriate
- [ ] Add actual endpoint and screenshot links to the submission summary
- [ ] Confirm troubleshooting scenario matches what was genuinely observed; revise it if a different issue occurred
- [ ] Include Terraform plan/apply summary without secrets
- [ ] Run the validation workflow successfully

## Submission

- [ ] Push to a personal Git repository
- [ ] Review commit history for secrets
- [ ] Share repository access with the reviewer
- [ ] Include cost-aware limitations and skipped free-tier features
