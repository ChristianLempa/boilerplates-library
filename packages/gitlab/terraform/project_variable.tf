resource "gitlab_project_variable" "<< resource_name if resource_name != "" else "variable" >>" {
  project           = "<< projects.target >>"
<## CI/CD variable name only. Supply the value to Terraform separately.
@example DOCKER_REGISTRY
##>
  key               = "<< projects.variable_key >>"
  value             = var.gitlab_project_variable_value
<#-# Explain what the project variable controls without including its value.
@example Container registry hostname
##>
<% input projects.variable_description | default("") %>
<%- if projects.variable_description != "" %>
  description       = "<< projects.variable_description >>"
<%- endif %>
  environment_scope = "<< projects.variable_environment_scope | default("*") >>"
<% input projects.variable_type: ["env_var", "file"] | default("env_var") %>
  variable_type     = "<< projects.variable_type >>"
  protected         = << bool(projects.variable_protected) | default(false) >>
  masked            = << bool(projects.variable_masked) | default(false) >>
<%- if projects.variable_masked %>
  hidden            = << bool(projects.variable_hidden) | default(false) >>
<%- else %>
  hidden            = false
<%- endif %>
  raw               = << bool(projects.variable_raw) | default(true) >>
}

variable "gitlab_project_variable_value" {
  type      = string
  sensitive = true
}
