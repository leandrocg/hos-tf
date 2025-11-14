variable "project_name" {
  description = "Human-readable project name"
  type        = string
  default     = "Hackorsight"
}

variable "project_id_prefix" {
  description = "Prefix for the generated project_id"
  type        = string
  default     = "hackorsight"
}

variable "org_id" {
  description = "Organization ID to create the project under (optional if folder_id is set)"
  type        = string
  default     = ""
}

variable "folder_id" {
  description = "Folder ID to create the project under (optional if org_id is set)"
  type        = string
  default     = ""
}

variable "labels" {
  description = "Labels to apply to the project"
  type        = map(string)
  default     = {}
}

locals {
  parent_set = (var.org_id != "" || var.folder_id != "")
}

variable "billing_account_id" {
  description = "Billing account ID to link to the project (leave empty to skip)"
  type        = string
  default     = ""
}

variable "enabled_apis" {
  description = "APIs to enable on the project"
  type        = list(string)
  default     = [
    "serviceusage.googleapis.com",       # Ensure service usage is enabled first
    "searchconsole.googleapis.com",      # Google Search Console API
    "secretmanager.googleapis.com"       # Secret Manager for storing OAuth secrets
  ]
}

variable "create_oauth_secrets" {
  description = "Whether to create Secret Manager secrets for OAuth client id/secret"
  type        = bool
  default     = true
}

variable "oauth_client_id_secret_id" {
  description = "Secret ID for storing the OAuth Client ID"
  type        = string
  default     = "gsc_oauth_client_id"
}

variable "oauth_client_secret_secret_id" {
  description = "Secret ID for storing the OAuth Client Secret"
  type        = string
  default     = "gsc_oauth_client_secret"
}


