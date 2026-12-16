resource "gitlab_project_hook" "<< resource_name if resource_name != "" else "hook" >>" {
  project                 = "<< projects.target >>"
<## Destination for the selected project webhook events.
@example https://example.com/gitlab-webhook
##>
  url                     = "<< url(projects.hook_url) >>"
<%- input projects.hook_name | default("") %>
<%- if projects.hook_name != "" %>
  name                    = "<< projects.hook_name >>"
<%- endif %>
<#-# Describe which system receives the webhook.
@example Notify deployment system
##>
<% input projects.hook_description | default("") %>
<%- if projects.hook_description != "" %>
  description             = "<< projects.hook_description >>"
<%- endif %>
  token                   = var.webhook_token
  enable_ssl_verification = << projects.enable_ssl_verification | default(true) | lower >>
<#-# Limit push notifications to matching branches.
@example main
##>
<% input projects.push_events_branch_filter | default("") %>
<%- if projects.push_events_branch_filter != "" %>
  push_events_branch_filter = "<< projects.push_events_branch_filter >>"
<%- endif %>

  push_events           = << projects.push_events | default(true) | lower >>
  merge_requests_events = << projects.merge_requests_events | default(true) | lower >>
  pipeline_events       = << projects.pipeline_events | default(true) | lower >>
  job_events            = << projects.job_events | default(false) | lower >>
  tag_push_events       = << projects.tag_push_events | default(false) | lower >>
  releases_events       = << projects.releases_events | default(false) | lower >>
  deployment_events     = << projects.deployment_events | default(false) | lower >>
  issues_events         = << projects.issues_events | default(false) | lower >>
  note_events           = << projects.note_events | default(false) | lower >>
  wiki_page_events      = << projects.wiki_page_events | default(false) | lower >>
}

variable "webhook_token" {
  type      = string
  sensitive = true
}
