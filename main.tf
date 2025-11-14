resource "random_id" "project_suffix" {
  byte_length = 2
}

locals {
  project_id = lower(replace("${var.project_id_prefix}-${random_id.project_suffix.hex}", "_", "-"))
}

resource "google_project" "this" {
  name       = var.project_name
  project_id = local.project_id

  # Set exactly one of these; null is acceptable for the unused one
  org_id    = var.org_id    != "" ? var.org_id    : null
  folder_id = var.folder_id != "" ? var.folder_id : null

  # Optionally link billing directly via project resource (preferred)
  billing_account = var.billing_account_id != "" ? var.billing_account_id : null

  labels = var.labels

  lifecycle {
    prevent_destroy = false
  }
}

# Validation: require at least one parent input (org or folder)
// No parent validation: allows creating a project without org/folder parent when both variables are empty

# Enable required APIs
resource "google_project_service" "apis" {
  for_each                   = toset(var.enabled_apis)
  project                    = google_project.this.project_id
  service                    = each.value
  disable_on_destroy         = false
  disable_dependent_services = false

  # Enabling services generally requires billing to be active;
  # linking via google_project.billing_account above ensures order
  depends_on = [google_project.this]
}

# (Optional) Create Secret Manager secrets to store OAuth credentials
resource "google_secret_manager_secret" "oauth_client_id" {
  count     = var.create_oauth_secrets ? 1 : 0
  project   = google_project.this.project_id
  secret_id = var.oauth_client_id_secret_id
  replication {
    auto {}
  }

  depends_on = [google_project_service.apis]
}

resource "google_secret_manager_secret" "oauth_client_secret" {
  count     = var.create_oauth_secrets ? 1 : 0
  project   = google_project.this.project_id
  secret_id = var.oauth_client_secret_secret_id
  replication {
    auto {}
  }

  depends_on = [google_project_service.apis]
}
