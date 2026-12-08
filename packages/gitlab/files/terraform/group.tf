resource "gitlab_group" "<< tf_group_resource_name >>" {
  name        = "<< group_name >>"
  path        = "<< tf_group_path >>"
<%- if parent_id %>
  parent_id   = << parent_id >>
<%- endif %>
<%- if tf_group_description %>
  description = "<< tf_group_description >>"
<%- endif %>

  visibility_level                   = "<< tf_group_visibility_level >>"
  project_creation_level             = "<< project_creation_level >>"
  subgroup_creation_level            = "<< subgroup_creation_level >>"
  request_access_enabled             = << tf_group_request_access_enabled | lower >>
  lfs_enabled                        = << tf_group_lfs_enabled | lower >>
  require_two_factor_authentication  = << require_two_factor_authentication | lower >>
  two_factor_grace_period            = << two_factor_grace_period >>
  permanently_remove_on_delete       = << permanently_remove_on_delete | lower >>
}

