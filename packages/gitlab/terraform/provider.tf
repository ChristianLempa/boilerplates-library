terraform {
  required_version = "<< terraform.required_version | default(">= 1.6.0") >>"

  required_providers {
    gitlab = {
      source  = "gitlabhq/gitlab"
      version = "<< terraform.gitlab_provider_version | default("~> 19.1") >>"
    }
  }
}

provider "gitlab" {
<%- if terraform.gitlab_base_url != "" %>
  base_url = var.gitlab_base_url
<%- endif %>

<%- if terraform.gitlab_cacert_file != "" %>
  cacert_file = var.gitlab_cacert_file
<%- endif %>
  insecure    = var.gitlab_skip_tls_verify
}
