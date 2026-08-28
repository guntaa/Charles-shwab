variable "project_id" { type = string }
variable "name" { type = string }
variable "region" { type = string }
variable "zones" { type = list(string) }
variable "network_id" { type = string }
variable "subnetwork_id" { type = string }
variable "pods_range_name" { type = string }
variable "services_range_name" { type = string }
variable "master_ipv4_cidr_block" { type = string }
variable "node_service_account" { type = string }
variable "node_machine_type" { type = string }
variable "min_nodes_per_zone" { type = number }
variable "max_nodes_per_zone" { type = number }
variable "enable_private_nodes" { type = bool }
variable "master_authorized_cidrs" {
  type = list(object({ cidr_block = string, display_name = string }))
}
variable "labels" { type = map(string) }
