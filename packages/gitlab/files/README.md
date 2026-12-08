# GitLab

GitLab and GitLab Runner deployments, plus Terraform configuration for groups and projects.

Outputs: [`deployment/`](deployment/), [`terraform/`](terraform/).

The server and Runner Compose files are separate deployments. Keep `terraform/provider.tf` and `terraform/provider_variables.tf` with the Terraform resources you choose. Provide sensitive group/project variable values independently via `TF_VAR_gitlab_group_variable_value` and `TF_VAR_gitlab_project_variable_value` when using those resources.
