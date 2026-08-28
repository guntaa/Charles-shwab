# GCP Multi-Cluster GKE Observability Assessment

Production-style, assessment-ready reference implementation for two regional GKE clusters, two web applications, multi-pod deployments, centralized logging, BigQuery log analytics, Managed Service for Prometheus, and Grafana.

## What this repository delivers

- Terraform-managed VPC, subnets, secondary ranges, Cloud NAT, firewall rules, Artifact Registry, BigQuery log sink, IAM, and two GKE clusters
- Two small Python web applications with health, readiness, structured JSON logging, synthetic latency/errors, and Prometheus metrics
- Kubernetes Deployments, Services, HPAs, PodDisruptionBudgets, ConfigMaps, PodMonitoring, and optional Ingress
- Four-panel Grafana dashboard definition
- BigQuery schema notes and reusable SQL queries
- Architecture, runbook, validation checklist, troubleshooting scenario, and design decisions
- GitHub Actions validation workflow

> Important: GKE and external load balancers can incur charges. Review `docs/COSTS_AND_FREE_TIER.md`, set a budget, and destroy resources after the demo. Features that are not practical for an assessment budget are optional.

## Architecture

```mermaid
flowchart TD
  U[Customer] --> DNS[Cloud DNS / demo endpoints]
  DNS --> GLB[Optional global HTTPS load balancer]
  GLB --> C1[GKE primary - us-central1]
  GLB --> C2[GKE secondary - us-east1]
  C1 --> APPS1[Web A + Web B pods]
  C2 --> APPS2[Web A + Web B pods]
  C1 --> LOG[Cloud Logging]
  C2 --> LOG
  LOG --> BQ[BigQuery]
  C1 --> GMP[Managed Prometheus]
  C2 --> GMP
  BQ --> GF[Grafana]
  GMP --> GF
```

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for the full design.

## Quick start

### Prerequisites

- A GCP project attached to a billing account
- `gcloud`, Terraform >= 1.6, Docker, and `kubectl`
- Permissions to enable APIs and create networking, GKE, IAM, BigQuery, logging sinks, and Artifact Registry resources

### 1. Authenticate and configure

```bash
gcloud auth application-default login
gcloud auth login
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Edit `terraform/terraform.tfvars` with your project ID and regions.

### 2. Provision infrastructure

```bash
cd terraform
terraform init
terraform validate
terraform plan
terraform apply
cd ..
```

### 3. Build and push both applications

```bash
export PROJECT_ID="$(cd terraform && terraform output -raw project_id)"
export REGION="$(cd terraform && terraform output -raw primary_region)"
gcloud auth configure-docker "${REGION}-docker.pkg.dev"

docker build -f apps/web-a/Dockerfile -t "${REGION}-docker.pkg.dev/${PROJECT_ID}/assessment/web-a:1.0.0" .
docker build -f apps/web-b/Dockerfile -t "${REGION}-docker.pkg.dev/${PROJECT_ID}/assessment/web-b:1.0.0" .
docker push "${REGION}-docker.pkg.dev/${PROJECT_ID}/assessment/web-a:1.0.0"
docker push "${REGION}-docker.pkg.dev/${PROJECT_ID}/assessment/web-b:1.0.0"
```

### 4. Deploy to both clusters

```bash
./scripts/deploy.sh
./scripts/verify.sh
```

### 5. Generate demonstration traffic

```bash
kubectl --context gke-primary -n assessment port-forward svc/web-a 8080:80
# In a second terminal:
./scripts/generate-traffic.sh http://localhost:8080
```

### 6. Collect assessment evidence

Follow [`docs/EVIDENCE_CHECKLIST.md`](docs/EVIDENCE_CHECKLIST.md) to capture:

- Working cluster and application endpoint
- Grafana dashboard screenshot/export
- BigQuery query results
- Troubleshooting write-up

## Repository layout

```text
apps/                 Two containerized web applications
terraform/            GCP infrastructure as code
kubernetes/           Workload and observability manifests
observability/        Grafana dashboard and BigQuery SQL
scripts/              Deployment, verification, and traffic helpers
docs/                 Architecture, setup, costs, evidence, and troubleshooting
.github/workflows/    Automated validation
```

## Clean up

```bash
kubectl --context gke-primary delete -k kubernetes/overlays/primary --ignore-not-found
kubectl --context gke-secondary delete -k kubernetes/overlays/secondary --ignore-not-found
cd terraform
terraform destroy
```
