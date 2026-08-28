output "project_id" { value = var.project_id }
output "primary_region" { value = var.primary_region }
output "secondary_region" { value = var.secondary_region }
output "primary_cluster_name" { value = module.primary_cluster.cluster_name }
output "secondary_cluster_name" { value = var.enable_secondary_cluster ? module.secondary_cluster[0].cluster_name : null }
output "artifact_registry" { value = google_artifact_registry_repository.apps.name }
output "bigquery_dataset" { value = google_bigquery_dataset.gke_logs.dataset_id }

output "get_credentials_commands" {
  value = compact([
    "gcloud container clusters get-credentials ${module.primary_cluster.cluster_name} --region ${var.primary_region} --project ${var.project_id}",
    var.enable_secondary_cluster ? "gcloud container clusters get-credentials ${module.secondary_cluster[0].cluster_name} --region ${var.secondary_region} --project ${var.project_id}" : "",
  ])
}
