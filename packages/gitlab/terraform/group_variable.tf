resource "gitlab_group_variable" "<< resource_name if resource_name != "" else "variable" >>" {
<## Group ID or full path, for example platform/team.
@example platform/team
##>
  group             = "<< groups.variable_group >>"
<## CI/CD variable name only. Supply the value to Terraform separately.
@example DOCKER_REGISTRY
##>
  key               = "<< groups.variable_key >>"
  value             = var.gitlab_group_variable_value
<#-# Explain what the group variable controls without including its value.
@example Container registry hostname
##>
<% input groups.variable_description | default("") %>
<%- if groups.variable_description != "" %>
  description       = "<< groups.variable_description >>"
<%- endif %>
  environment_scope = "<< groups.variable_environment_scope | default("*") >>"
<% input groups.variable_type: ["env_var", "file"] | default("env_var") %>
  variable_type     = "<< groups.variable_type >>"
  protected         = << bool(groups.variable_protected) | default(false) >>
  masked            = << bool(groups.variable_masked) | default(false) >>
<%- if groups.variable_masked %>
  hidden            = << bool(groups.variable_hidden) | default(false) >>
<%- else %>
  hidden            = false
<%- endif %>
  raw               = << bool(groups.variable_raw) | default(true) >>
}

variable "gitlab_group_variable_value" {
  type      = string
  sensitive = true
}
