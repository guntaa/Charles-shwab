# Cost and free-tier strategy

GKE clusters, compute nodes, Cloud NAT, external load balancers, BigQuery storage/queries, log ingestion, and inter-region traffic can create charges. Exact prices change by region and date, so confirm them in the Google Cloud pricing calculator before applying.

Cost controls for this assessment:

- Use a new project with a low budget alert.
- Rehearse with `enable_secondary_cluster = false`; enable the second cluster only for final evidence.
- Keep autoscaling limits small and use the default `e2-standard-2` nodes.
- Use port-forwarding for early tests; create a public Ingress only when capturing endpoint evidence.
- Restrict log export to Kubernetes resources and use bounded time filters in BigQuery.
- Use Grafana Cloud free tier or local Grafana.
- Skip MCI/MCS, Anthos Service Mesh, Cloud Armor, Cloud SQL, Memorystore, Cloud Trace, and Profiler when cost or eligibility is a concern; document the design instead.
- Destroy the Ingress and Terraform stack immediately after evidence collection.

The recruiter explicitly allows skipping features unavailable in the free tier. The README clearly separates implemented core capabilities from optional enterprise enhancements.
