resource "google_bigquery_dataset" "application" {
  dataset_id                  = "gke_application_logs"
  location                    = "US"
  default_table_expiration_ms = 604800000
  delete_contents_on_destroy  = false
}

resource "google_logging_project_sink" "application" {
  name                   = "gke-application-logs"
  destination            = "bigquery.googleapis.com/projects/${var.project_id}/datasets/${google_bigquery_dataset.application.dataset_id}"
  filter                 = "resource.type=\"k8s_container\" AND resource.labels.namespace_name=\"observability-lab\" AND (jsonPayload.app=\"app-a\" OR jsonPayload.app=\"app-b\")"
  unique_writer_identity = true
  bigquery_options {
    use_partitioned_tables = true
  }
}

resource "google_bigquery_dataset_iam_member" "writer" {
  dataset_id = google_bigquery_dataset.application.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = google_logging_project_sink.application.writer_identity
}

resource "google_bigquery_dataset_iam_member" "grafana" {
  dataset_id = google_bigquery_dataset.application.dataset_id
  role       = "roles/bigquery.dataViewer"
  member     = "serviceAccount:grafana-bigquery@${var.project_id}.iam.gserviceaccount.com"
}

resource "google_bigquery_dataset" "system" {
  dataset_id                  = "gke_platform_system_logs"
  location                    = "US"
  default_table_expiration_ms = 604800000
  delete_contents_on_destroy  = false
}

resource "google_logging_project_sink" "system" {
  name                   = "gke-platform-system-logs"
  destination            = "bigquery.googleapis.com/projects/${var.project_id}/datasets/${google_bigquery_dataset.system.dataset_id}"
  filter                 = "resource.type=(\"k8s_cluster\" OR \"k8s_node\" OR \"http_load_balancer\")"
  unique_writer_identity = true
  bigquery_options {
    use_partitioned_tables = true
  }
}

resource "google_bigquery_dataset_iam_member" "system_writer" {
  dataset_id = google_bigquery_dataset.system.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = google_logging_project_sink.system.writer_identity
}
