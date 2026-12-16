resource "gitlab_project_environment" "<< resource_name if resource_name != "" else "environment" >>" {
<## ID or full path of the existing project for environments, hooks, milestones, and project variables.
@example group/project
##>
  project             = "<< projects.target >>"
  name                = "<< projects.environment_name | default("production") >>"
<#-# Explain how this deployment environment is used.
@example Production environment
##>
<% input projects.environment_description | default("") %>
<%- if projects.environment_description != "" %>
  description         = "<< projects.environment_description >>"
<%- endif %>
<#-# Optional link to the deployed application.
@example https://app.example.com
##>
<% input projects.environment_external_url | default("") %>
<%- if projects.environment_external_url != "" %>
  external_url        = "<< projects.environment_external_url >>"
<%- endif %>
<% input projects.tier: ["production", "staging", "testing", "development", "other"] | default("production") %>
  tier                = "<< projects.tier >>"
<%- input projects.kubernetes_namespace | default("") %>
<%- if projects.kubernetes_namespace != "" %>
  kubernetes_namespace = "<< projects.kubernetes_namespace >>"
<%- endif %>
  stop_before_destroy = << projects.stop_before_destroy | default(true) | lower >>
}
