<## Use the numeric namespace ID, or 0 to look up a group or user instead.
@example 123456
##>
<% input int(projects.namespace_id) | min(0) | default(0) %>
<## Look up the project namespace by group path instead of a numeric ID.
@example platform/team
##>
<% input projects.namespace_group_full_path | default("") %>
<% if projects.namespace_id == 0 and projects.namespace_group_full_path != "" -%>
data "gitlab_group" "project_namespace" {
  full_path = "<< projects.namespace_group_full_path >>"
}

<% endif -%>
<## Look up a personal namespace when no group path or numeric ID is set.
@example octocat
##>
<% input projects.namespace_user_username | default("") %>
<% if projects.namespace_id == 0 and projects.namespace_group_full_path == "" and projects.namespace_user_username != "" -%>
data "gitlab_user" "project_namespace" {
  username = "<< projects.namespace_user_username >>"
}

<% endif -%>
resource "gitlab_project" "<< resource_name if resource_name != "" else "project" >>" {
<## Display name for the new project.
@example my-app
##>
  name = "<< projects.name >>"
<#-# Leave blank to let GitLab derive the URL path from the project name.
@example my-app
##>
<% input projects.path | default("") %>
<%- if projects.path != "" %>
  path = "<< projects.path >>"
<%- endif %>
<%- if projects.namespace_id != 0 %>
  namespace_id = << projects.namespace_id >>
<%- elif projects.namespace_group_full_path != "" %>
  namespace_id = data.gitlab_group.project_namespace.id
<%- elif projects.namespace_user_username != "" %>
  namespace_id = data.gitlab_user.project_namespace.namespace_id
<%- endif %>
<#-# Describe the repository on its GitLab project page.
@example Application repository
@multiline
##>
<% input projects.description | default("") %>
<%- if projects.description != "" %>
  description = "<< projects.description >>"
<%- endif %>
<% input projects.visibility_level: ["private", "internal", "public"] | default("private") %>
  visibility_level       = "<< projects.visibility_level >>"
  default_branch         = "<< projects.default_branch | default("main") >>"
  initialize_with_readme = << projects.initialize_with_readme | default(true) | lower >>
  lfs_enabled            = << projects.lfs_enabled | default(true) | lower >>
  request_access_enabled = << projects.request_access_enabled | default(false) | lower >>
  shared_runners_enabled = << projects.shared_runners_enabled | default(true) | lower >>
<#-# Comma-separated project topics.
@example terraform,homelab,app
##>
<% input projects.topics | default("") %>
<%- if projects.topics != "" %>
  topics = [
    for topic in split(",", "<< projects.topics >>") : trimspace(topic)
    if trimspace(topic) != ""
  ]
<%- endif %>
}
