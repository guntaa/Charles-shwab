# Architecture and design decisions

## Goal

Run two independent stateless applications in two regional GKE clusters with repeatable infrastructure, resilient deployments, centralized logs, metrics, and evidence suitable for an engineering assessment.

## Request path

1. A customer resolves the application hostname through Cloud DNS.
2. In the enterprise design, a global external HTTPS load balancer terminates TLS and applies Cloud Armor policy.
3. Multi-cluster Ingress or Gateway routes to a healthy cluster-specific network endpoint group.
4. GKE Ingress/Gateway routes to a Kubernetes Service.
5. The Service distributes requests to ready pods.
6. Responses return through the same path. Application metrics are scraped by Managed Prometheus and structured stdout logs are collected by GKE.

For a budget-conscious assessment, the repository defaults to independent Service endpoints/port-forwarding. The global load balancer and multi-cluster feature are described but not automatically provisioned because fleet registration, MCI licensing/requirements, domains, certificates, and load-balancer resources can increase cost and setup time.

## Infrastructure

| Area | Implementation | Rationale |
|---|---|---|
| Project | Existing billing-enabled project | Project creation depends on organization and billing permissions |
| Network | Custom global VPC | Predictable addressing and no default network dependency |
| Subnets | One regional subnet per cluster | Failure-domain and address separation |
| Pod/service IPs | VPC-native alias ranges | Native GKE routing and NEG support |
| Egress | One Cloud NAT per region | Private-node outbound access without public node IPs |
| Clusters | Regional GKE Standard | Control-plane HA and explicit node-pool control |
| Nodes | Autoscaled general-purpose pool | Simple, economical assessment footprint |
| Identity | Dedicated node SA + Workload Identity | Avoid broad default compute credentials |
| Images | Regional Artifact Registry | Integrated, private container distribution |
| Logs | Cloud Logging sink to BigQuery | Long-form SQL analytics and Grafana queries |
| Metrics | Managed Prometheus | PromQL with managed collection/storage |

## Workload resilience

Each application has two replicas, zero-unavailable rolling updates, readiness/liveness probes, resource requests/limits, HPA, and a PodDisruptionBudget. Containers run as a non-root user, drop Linux capabilities, use a read-only root filesystem, and expose no secrets.

## IAM model

The Terraform provisions the minimal node runtime roles. In an organization, human and pipeline access would normally be bound through groups:

- Developers: view clusters/logs and deploy only to development namespaces
- Operations: cluster administration and incident response
- SRE: monitoring, logging, SLOs, and controlled production operations
- CI/CD: Artifact Registry writer plus namespace-scoped deploy permissions

Group identities are intentionally variables/organizational decisions rather than invented addresses in this assessment.

## High availability and DR

- Regional control planes and nodes span two zones per region.
- Two clusters limit regional blast radius.
- Stateless apps are deployed symmetrically.
- Global health-based traffic management can fail over between clusters.
- Stateful services should use multi-region or cross-region capabilities appropriate to their RPO/RTO; state is deliberately outside these sample apps.

## Security extensions

Recommended production additions: private control-plane endpoint, organization policies, Binary Authorization, vulnerability scanning, Secret Manager CSI, Cloud Armor, managed certificates, VPC Service Controls, policy-as-code, audit-log sinks, and image signing/attestation.
