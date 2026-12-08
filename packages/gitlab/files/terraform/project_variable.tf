resource "gitlab_project_variable" "<< tf_project_variable_resource_name >>" {
  project           = "<< tf_project_variable_project >>"
  key               = "<< tf_project_variable_key >>"
  value             = var.gitlab_project_variable_value
<%- if tf_project_variable_description %>
  description       = "<< tf_project_variable_description >>"
<%- endif %>
  environment_scope = "<< tf_project_variable_environment_scope >>"
  variable_type     = "<< tf_project_variable_variable_type >>"
  protected         = << tf_project_variable_protected | lower >>
  masked            = << tf_project_variable_masked | lower >>
  hidden            = << tf_project_variable_hidden | lower >>
  raw               = << tf_project_variable_raw | lower >>
}


variable "gitlab_project_variable_value" {
  type      = string
  sensitive = true
}
