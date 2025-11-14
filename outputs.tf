output "project_id" {
  description = "The generated GCP project ID"
  value       = google_project.this.project_id
}

output "project_name" {
  description = "The GCP project name"
  value       = google_project.this.name
}

output "enabled_apis" {
  description = "APIs enabled on the project"
  value       = var.enabled_apis
}

output "oauth_client_id_secret" {
  description = "Secret Manager secret ID for OAuth Client ID (create versions manually)"
  value       = var.oauth_client_id_secret_id
}

output "oauth_client_secret_secret" {
  description = "Secret Manager secret ID for OAuth Client Secret (create versions manually)"
  value       = var.oauth_client_secret_secret_id
}


