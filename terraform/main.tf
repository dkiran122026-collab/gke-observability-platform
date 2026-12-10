provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# STARTER ONLY. Creates a new cluster if applied; does not import the live cluster.
resource "google_container_cluster" "observability" {
  name     = var.cluster_name
  location = var.zone
  deletion_protection = true
  initial_node_count = 1
  node_config {
    machine_type = "e2-medium"
    disk_type    = "pd-standard"
    disk_size_gb = 30
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
  monitoring_config {
    managed_prometheus { enabled = true }
  }
}
