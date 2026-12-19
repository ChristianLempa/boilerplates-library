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
  enable_ssl_verification = << bool(projects.enable_ssl_verification) | default(true) >>
<#-# Limit push notifications to matching branches.
@example main
##>
<% input projects.push_events_branch_filter | default("") %>
<%- if projects.push_events_branch_filter != "" %>
  push_events_branch_filter = "<< projects.push_events_branch_filter >>"
<%- endif %>

  push_events           = << bool(projects.push_events) | default(true) >>
  merge_requests_events = << bool(projects.merge_requests_events) | default(true) >>
  pipeline_events       = << bool(projects.pipeline_events) | default(true) >>
  job_events            = << bool(projects.job_events) | default(false) >>
  tag_push_events       = << bool(projects.tag_push_events) | default(false) >>
  releases_events       = << bool(projects.releases_events) | default(false) >>
  deployment_events     = << bool(projects.deployment_events) | default(false) >>
  issues_events         = << bool(projects.issues_events) | default(false) >>
  note_events           = << bool(projects.note_events) | default(false) >>
  wiki_page_events      = << bool(projects.wiki_page_events) | default(false) >>
}

variable "webhook_token" {
  type      = string
  sensitive = true
}
