resource "gitlab_group_variable" "<< tf_group_variable_resource_name >>" {
  group             = "<< group >>"
  key               = "<< tf_group_variable_key >>"
  value             = var.gitlab_group_variable_value
<%- if tf_group_variable_description %>
  description       = "<< tf_group_variable_description >>"
<%- endif %>
  environment_scope = "<< tf_group_variable_environment_scope >>"
  variable_type     = "<< tf_group_variable_variable_type >>"
  protected         = << tf_group_variable_protected | lower >>
  masked            = << tf_group_variable_masked | lower >>
  hidden            = << tf_group_variable_hidden | lower >>
  raw               = << tf_group_variable_raw | lower >>
}


variable "gitlab_group_variable_value" {
  type      = string
  sensitive = true
}
