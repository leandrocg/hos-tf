# hos-tf – Terraform for Google Search Console OAuth Infrastructure

This directory contains Terraform to provision the GCP pieces needed for an agent that authenticates users via OAuth 2.0 and calls the Google Search Console API.

Hybrid approach: Terraform creates the GCP project, links billing, enables APIs, and creates Secret Manager secrets. Google’s OAuth consent screen and OAuth Client ID must be created manually in the Console.

## What Terraform creates
- GCP Project (unique `project_id` generated)
- Billing linkage (if `billing_account_id` provided)
- Enabled APIs:
  - `serviceusage.googleapis.com`
  - `searchconsole.googleapis.com` (Search Console API)
  - `secretmanager.googleapis.com`
- Secret Manager secrets (no versions/values yet):
  - `gsc_oauth_client_id`
  - `gsc_oauth_client_secret`

## Prerequisites
- Terraform 1.5.x+
- gcloud CLI (or a service account key)
- Permissions:
  - Project Creator (if creating projects)
  - Billing Account User on the chosen billing account

Authenticate (choose one):
- gcloud
  ```bash
  gcloud auth login
  gcloud auth application-default login
  ```
- Service account
  ```bash
  export GOOGLE_APPLICATION_CREDENTIALS=/path/to/key.json
  ```

## Variables
Defined in `variables.tf`:
- `project_name` (default: "Hackorsight")
- `project_id_prefix` (default: "hackorsight")
- `org_id` or `folder_id` (both optional; project can be created with no parent)
- `billing_account_id` (required to link billing)
- `enabled_apis` (defaults include Service Usage, Search Console, Secret Manager)
- `create_oauth_secrets` (default: true)
- `oauth_client_id_secret_id` (default: `gsc_oauth_client_id`)
- `oauth_client_secret_secret_id` (default: `gsc_oauth_client_secret`)

## Quick start
```bash
cd hos-tf
terraform init

# Link billing and enable APIs
terraform apply -var 'billing_account_id=YOUR-BILLING-ID'
```
Notes:
- If you have an organization/folder and want to parent the project, also pass `-var 'org_id=123456789012'` or `-var 'folder_id=456789012345'`.
- Outputs will print the generated `project_id` and the enabled APIs list.

## Manual steps (Google Auth Platform UI)
Create your OAuth consent and client (cannot be automated via Terraform):
1) Open Console → Google Auth Platform (or APIs & Services → OAuth consent screen)
2) Branding/Audience
   - Set basic app info.
   - Audience: External. If in Testing, add your Google account under Test users.
3) Data access
   - Add scope: `https://www.googleapis.com/auth/webmasters.readonly` (Sensitive).
4) Clients
   - Create OAuth client → Web application.
   - Authorized redirect URIs: add your agent callback URL, e.g. `https://<your-public-url>/oauth/google/callback` (use ngrok for dev).
   - Copy the Client ID and Client Secret.

## Store secrets in Secret Manager
After Terraform completes and you created the client:
```bash
PROJECT_ID=$(terraform output -raw project_id)

gcloud secrets versions add gsc_oauth_client_id \
  --data-file=<(echo -n 'YOUR_CLIENT_ID') \
  --project "$PROJECT_ID"

gcloud secrets versions add gsc_oauth_client_secret \
  --data-file=<(echo -n 'YOUR_CLIENT_SECRET') \
  --project "$PROJECT_ID"
```
(Optionally) grant your runtime identity access:
```bash
# Example: grant a service account read access
SA_EMAIL="your-sa@${PROJECT_ID}.iam.gserviceaccount.com"
gcloud secrets add-iam-policy-binding gsc_oauth_client_id \
  --member="serviceAccount:${SA_EMAIL}" \
  --role="roles/secretmanager.secretAccessor" \
  --project "$PROJECT_ID"

gcloud secrets add-iam-policy-binding gsc_oauth_client_secret \
  --member="serviceAccount:${SA_EMAIL}" \
  --role="roles/secretmanager.secretAccessor" \
  --project "$PROJECT_ID"
```

## Development tips
- Use ngrok (or similar) to expose your local callback endpoint:
  ```bash
  ngrok http 8081
  # set Authorized redirect URI to: https://<NGROK-ID>.ngrok.io/oauth/google/callback
  ```
- Redirect URIs must be HTTPS for Web clients.

## Troubleshooting
- “Unsupported Terraform Core version”: relax `required_version` (we set `>= 1.5.0, < 2.0.0`).
- Can’t enable Search Console API: use `searchconsole.googleapis.com` (not `webmasters.googleapis.com`). Ensure `serviceusage.googleapis.com` is enabled first.
- Permission errors enabling services: ensure billing is linked and your identity has the right roles. Sometimes project creation needs a minute to propagate; retry after 1–2 minutes.
- No organization: ok; this config allows creating a project without a parent. If your policy forbids it, use an org/folder with `Project Creator`.

## Next steps (application)
- In your MCP server, read the Client ID/Secret (from Secret Manager or env vars).
- Implement tools:
  - `gsc-auth/start`: build auth URL (code flow, offline access, prompt=consent, include scope).
  - `/oauth/google/callback`: exchange code for tokens and store them per session.
  - `gsc-auth/status` and `gsc-auth/disconnect`.
- Then call Search Console API (sites list, searchanalytics query) using the tokens.


