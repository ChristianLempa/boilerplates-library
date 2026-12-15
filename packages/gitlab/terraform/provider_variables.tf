<## Include the /api/v4/ suffix for self-managed GitLab.
@example https://gitlab.example.com/api/v4/
##>
<%- if terraform.gitlab_base_url != "" %>
variable "gitlab_base_url" {
  description = "GitLab API base URL. For self-managed GitLab, include the /api/v4/ suffix."
  type        = string
  default     = "<< terraform.gitlab_base_url | default("https://gitlab.com/api/v4/") >>"
}

<%- endif %>

<## Path to a trusted CA bundle on the machine running Terraform.
@example /etc/ssl/certs/gitlab-ca.pem
##>
<% input terraform.gitlab_cacert_file | default("") %>
<%- if terraform.gitlab_cacert_file != "" %>
variable "gitlab_cacert_file" {
  description = "Path to a custom CA certificate bundle used by the GitLab provider."
  type        = string
  default     = "<< terraform.gitlab_cacert_file >>"
}

<%- endif %>
variable "gitlab_skip_tls_verify" {
  description = "Skip GitLab TLS certificate verification. Use only for self-signed lab endpoints when a CA bundle is not available."
  type        = bool
<## Disable TLS certificate verification. Use only for self-signed lab endpoints when a CA bundle is not available. ##>
  default     = << terraform.gitlab_skip_tls_verify | default(false) | lower >>
}
