<## Local Terraform label. Leave blank to keep each resource’s default address.
@example example
##>
<% input resource_name | default("") %>
resource "gitlab_group" "<< resource_name if resource_name != "" else "group" >>" {
<## Display name of the new GitLab group.
@example Platform Engineering
##>
  name        = "<< groups.name >>"
<## URL segment for the new group, without a leading slash.
@example platform-engineering
##>
  path        = "<< groups.path >>"
<#-# Use the numeric parent group ID for a subgroup, or 0 for a top-level group.
@example 123456
##>
<% input int(groups.parent_id) | min(0) | default(0) %>
<%- if groups.parent_id != 0 %>
  parent_id   = << groups.parent_id >>
<%- endif %>
<#-# Describe the group on its GitLab overview page.
@example Platform engineering projects
@multiline
##>
<% input groups.description | default("") %>
<%- if groups.description != "" %>
  description = "<< groups.description >>"
<%- endif %>

<% input groups.visibility_level: ["private", "internal", "public"] | default("private") %>
  visibility_level                   = "<< groups.visibility_level >>"
<% input groups.project_creation_level: ["noone", "maintainer", "developer"] | default("maintainer") %>
  project_creation_level             = "<< groups.project_creation_level >>"
<% input groups.subgroup_creation_level: ["owner", "maintainer"] | default("maintainer") %>
  subgroup_creation_level            = "<< groups.subgroup_creation_level >>"
  request_access_enabled             = << groups.request_access_enabled | default(false) | lower >>
  lfs_enabled                        = << groups.lfs_enabled | default(true) | lower >>
  require_two_factor_authentication  = << groups.require_two_factor_authentication | default(false) | lower >>
<## Hours allowed to set up two-factor authentication.
@unit hours
##>
  two_factor_grace_period            = << groups.two_factor_grace_period | default(48) >>
  permanently_remove_on_delete       = << groups.permanently_remove_on_delete | default(false) | lower >>
}
