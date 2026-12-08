resource "gitlab_project_milestone" "<< tf_project_milestone_resource_name >>" {
  project = "<< tf_project_milestone_project >>"
  title   = "<< title >>"
<%- if tf_project_milestone_description %>
  description = "<< tf_project_milestone_description >>"
<%- endif %>
<%- if start_date %>
  start_date = "<< start_date >>"
<%- endif %>
<%- if due_date %>
  due_date = "<< due_date >>"
<%- endif %>
  state = "<< state >>"
}

