locals {
  required_apis = toset([
    "artifactregistry.googleapis.com",
    "bigquery.googleapis.com",
    "compute.googleapis.com",
    "container.googleapis.com",
    "iam.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
  ])
}

resource "google_project_service" "apis" {
  for_each           = local.required_apis
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_compute_network" "main" {
  name                    = "assessment-vpc"
  auto_create_subnetworks = false
  routing_mode            = "GLOBAL"
  depends_on              = [google_project_service.apis]
}

resource "google_compute_subnetwork" "primary" {
  name          = "gke-primary-subnet"
  region        = var.primary_region
  network       = google_compute_network.main.id
  ip_cidr_range = "10.10.0.0/20"
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "primary-pods"
    ip_cidr_range = "10.20.0.0/16"
  }
  secondary_ip_range {
    range_name    = "primary-services"
    ip_cidr_range = "10.30.0.0/20"
  }
}

resource "google_compute_subnetwork" "secondary" {
  count         = var.enable_secondary_cluster ? 1 : 0
  name          = "gke-secondary-subnet"
  region        = var.secondary_region
  network       = google_compute_network.main.id
  ip_cidr_range = "10.11.0.0/20"
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "secondary-pods"
    ip_cidr_range = "10.40.0.0/16"
  }
  secondary_ip_range {
    range_name    = "secondary-services"
    ip_cidr_range = "10.50.0.0/20"
  }
}

resource "google_compute_router" "primary" {
  name    = "primary-router"
  region  = var.primary_region
  network = google_compute_network.main.id
}

resource "google_compute_router_nat" "primary" {
  name                               = "primary-nat"
  router                             = google_compute_router.primary.name
  region                             = google_compute_router.primary.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"
  subnetwork {
    name                    = google_compute_subnetwork.primary.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

resource "google_compute_router" "secondary" {
  count   = var.enable_secondary_cluster ? 1 : 0
  name    = "secondary-router"
  region  = var.secondary_region
  network = google_compute_network.main.id
}

resource "google_compute_router_nat" "secondary" {
  count                              = var.enable_secondary_cluster ? 1 : 0
  name                               = "secondary-nat"
  router                             = google_compute_router.secondary[0].name
  region                             = google_compute_router.secondary[0].region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"
  subnetwork {
    name                    = google_compute_subnetwork.secondary[0].id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

resource "google_compute_firewall" "internal" {
  name      = "allow-internal-cluster-traffic"
  network   = google_compute_network.main.name
  direction = "INGRESS"
  source_ranges = ["10.10.0.0/20", "10.11.0.0/20", "10.20.0.0/16", "10.40.0.0/16"]
  allow { protocol = "tcp" }
  allow { protocol = "udp" }
  allow { protocol = "icmp" }
  log_config { metadata = "INCLUDE_ALL_METADATA" }
}

resource "google_artifact_registry_repository" "apps" {
  location      = var.primary_region
  repository_id = "assessment"
  format        = "DOCKER"
  description   = "Assessment application images"
  depends_on    = [google_project_service.apis]
}

resource "google_service_account" "gke_nodes" {
  account_id   = "gke-assessment-nodes"
  display_name = "GKE assessment node service account"
}

resource "google_project_iam_member" "node_roles" {
  for_each = toset([
    "roles/artifactregistry.reader",
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/stackdriver.resourceMetadata.writer",
  ])
  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}

module "primary_cluster" {
  source = "./modules/gke"
  project_id              = var.project_id
  name                    = "gke-primary"
  region                  = var.primary_region
  zones                   = var.primary_zones
  network_id              = google_compute_network.main.id
  subnetwork_id           = google_compute_subnetwork.primary.id
  pods_range_name         = "primary-pods"
  services_range_name     = "primary-services"
  master_ipv4_cidr_block  = "172.16.0.0/28"
  node_service_account    = google_service_account.gke_nodes.email
  node_machine_type       = var.node_machine_type
  min_nodes_per_zone      = var.min_nodes_per_zone
  max_nodes_per_zone      = var.max_nodes_per_zone
  enable_private_nodes    = var.enable_private_nodes
  master_authorized_cidrs = var.master_authorized_cidrs
  labels                  = merge(var.labels, { cluster_role = "primary" })
  depends_on              = [google_project_service.apis, google_compute_router_nat.primary]
}

module "secondary_cluster" {
  count  = var.enable_secondary_cluster ? 1 : 0
  source = "./modules/gke"
  project_id              = var.project_id
  name                    = "gke-secondary"
  region                  = var.secondary_region
  zones                   = var.secondary_zones
  network_id              = google_compute_network.main.id
  subnetwork_id           = google_compute_subnetwork.secondary[0].id
  pods_range_name         = "secondary-pods"
  services_range_name     = "secondary-services"
  master_ipv4_cidr_block  = "172.16.0.16/28"
  node_service_account    = google_service_account.gke_nodes.email
  node_machine_type       = var.node_machine_type
  min_nodes_per_zone      = var.min_nodes_per_zone
  max_nodes_per_zone      = var.max_nodes_per_zone
  enable_private_nodes    = var.enable_private_nodes
  master_authorized_cidrs = var.master_authorized_cidrs
  labels                  = merge(var.labels, { cluster_role = "secondary" })
  depends_on              = [google_project_service.apis, google_compute_router_nat.secondary]
}

resource "google_bigquery_dataset" "gke_logs" {
  dataset_id                 = "gke_observability"
  location                   = "US"
  description                = "GKE and application logs exported from Cloud Logging"
  delete_contents_on_destroy = true
  labels                     = var.labels
}

resource "google_logging_project_sink" "gke_bigquery" {
  name                   = "gke-logs-to-bigquery"
  destination            = "bigquery.googleapis.com/projects/${var.project_id}/datasets/${google_bigquery_dataset.gke_logs.dataset_id}"
  filter                 = "resource.type=\"k8s_container\" OR resource.type=\"k8s_node\" OR resource.type=\"k8s_cluster\""
  unique_writer_identity = true
  bigquery_options { use_partitioned_tables = true }
}

resource "google_bigquery_dataset_iam_member" "sink_writer" {
  dataset_id = google_bigquery_dataset.gke_logs.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = google_logging_project_sink.gke_bigquery.writer_identity
}
