resource "gitlab_project_environment" "<< tf_project_environment_resource_name >>" {
  project             = "<< tf_project_environment_project >>"
  name                = "<< tf_project_environment_name >>"
<%- if tf_project_environment_description %>
  description         = "<< tf_project_environment_description >>"
<%- endif %>
<%- if tf_project_environment_external_url %>
  external_url        = "<< tf_project_environment_external_url >>"
<%- endif %>
  tier                = "<< tier >>"
<%- if kubernetes_namespace %>
  kubernetes_namespace = "<< kubernetes_namespace >>"
<%- endif %>
  stop_before_destroy = << stop_before_destroy | lower >>
}

