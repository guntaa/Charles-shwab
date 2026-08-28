variable "project_id" {
  description = "Existing GCP project ID with billing enabled."
  type        = string
}

variable "primary_region" {
  type    = string
  default = "us-central1"
}

variable "secondary_region" {
  type    = string
  default = "us-east1"
}

variable "primary_zones" {
  type    = list(string)
  default = ["us-central1-a", "us-central1-b"]
}

variable "secondary_zones" {
  type    = list(string)
  default = ["us-east1-b", "us-east1-c"]
}

variable "node_machine_type" {
  type    = string
  default = "e2-standard-2"
}

variable "min_nodes_per_zone" {
  type    = number
  default = 1
}

variable "max_nodes_per_zone" {
  type    = number
  default = 2
}

variable "enable_secondary_cluster" {
  description = "Set false for a lower-cost single-cluster rehearsal. Keep true for final evidence."
  type        = bool
  default     = true
}

variable "enable_private_nodes" {
  description = "Private nodes use Cloud NAT for egress. Public control-plane access is restricted by authorized networks."
  type        = bool
  default     = true
}

variable "master_authorized_cidrs" {
  description = "CIDRs allowed to reach GKE control planes. Replace the example before apply."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = [{ cidr_block = "0.0.0.0/0", display_name = "assessment-only-change-me" }]
}

variable "labels" {
  type = map(string)
  default = {
    environment = "assessment"
    managed_by  = "terraform"
  }
}
