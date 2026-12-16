resource "gitlab_project_milestone" "<< resource_name if resource_name != "" else "milestone" >>" {
  project = "<< projects.target >>"
<## Name the milestone on the target project.
@example v1.0
##>
  title   = "<< projects.milestone_title >>"
<#-# Summarize the milestone goals.
@example First stable release
@multiline
##>
<% input projects.milestone_description | default("") %>
<%- if projects.milestone_description != "" %>
  description = "<< projects.milestone_description >>"
<%- endif %>
<#-# Date in YYYY-MM-DD format.
@example 2026-01-01
##>
<% input projects.start_date | default("") %>
<%- if projects.start_date != "" %>
  start_date = "<< projects.start_date >>"
<%- endif %>
<#-# Date in YYYY-MM-DD format.
@example 2026-03-31
##>
<% input projects.due_date | default("") %>
<%- if projects.due_date != "" %>
  due_date = "<< projects.due_date >>"
<%- endif %>
<% input projects.state: ["active", "closed"] | default("active") %>
  state = "<< projects.state >>"
}
