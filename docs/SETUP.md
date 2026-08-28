# Step-by-step setup

## 1. Prepare GCP

Create or select a billing-enabled project and set a budget alert. Authenticate with `gcloud auth application-default login`. Copy `terraform.tfvars.example`, replace the project ID, and restrict `master_authorized_cidrs` to your public `/32`.

## 2. Provision

Run `terraform init`, `terraform fmt -check`, `terraform validate`, `terraform plan -out=tfplan`, and `terraform apply tfplan` from `terraform/`.

Expected resources include the custom VPC, two regional subnets with alias ranges, two routers/NATs, Artifact Registry, two regional GKE clusters, the BigQuery dataset, and the logging sink.

## 3. Build images

Run the build commands from the repository root because both Dockerfiles copy the shared application module. Push `web-a:1.0.0` and `web-b:1.0.0` to the `assessment` repository.

## 4. Deploy

Run `scripts/deploy.sh`. It obtains credentials, gives each kubeconfig context a stable name, replaces image placeholders during rendering, deploys both overlays, and waits for rollouts.

## 5. Verify endpoints

Run `scripts/verify.sh`. For low-cost evidence, port-forward each service:

```bash
kubectl --context gke-primary -n assessment port-forward svc/web-a 8080:80
curl -i http://localhost:8080/healthz
curl -i http://localhost:8080/
```

For a public endpoint, apply `kubernetes/optional/ingress.yaml`, wait for an address, and record the resulting billable load-balancer resource:

```bash
kubectl --context gke-primary apply -f kubernetes/optional/ingress.yaml
kubectl --context gke-primary -n assessment get ingress -w
```

## 6. Populate logs and metrics

Keep the port-forward running and execute `scripts/generate-traffic.sh http://localhost:8080`. Repeat for Web B. Logs can take several minutes to appear in BigQuery.

## 7. Run BigQuery queries

List the sink-created tables first, replace `PROJECT_ID`, and run the SQL in `observability/bigquery`. Save query results as screenshots or CSV exports.

## 8. Import Grafana dashboard

Follow `observability/grafana/README.md`, import the JSON, set the project variable, and validate all four panels over a six-hour window. Export the dashboard JSON and capture a screenshot.

## 9. Tear down

Delete Kubernetes Ingress resources first so their cloud load balancers are cleaned up, then run `terraform destroy`.
