---
boilerplates: 2
slug: gitlab-compose
name: GitLab
description: GitLab and GitLab Runner deployments, plus Terraform configuration for groups and projects.
tags: [traefik, gitlab, terraform, provider]
icon: selfhst:gitlab
color: orange
draft: false
---
# GitLab

GitLab and GitLab Runner deployments, plus Terraform configuration for groups and projects.

Outputs: [`deployment/`](deployment/), [`terraform/`](terraform/).

The server and Runner Compose files are separate deployments. Keep `terraform/provider.tf` and `terraform/provider_variables.tf` with the Terraform resources you choose. Provide sensitive group/project variable values independently via `TF_VAR_gitlab_group_variable_value` and `TF_VAR_gitlab_project_variable_value` when using those resources.

Leave **Resource Name** blank to keep the default Terraform addresses. Environments, webhooks, milestones, and project variables use the same **Target Project**; render separately and keep the relevant files if those resources belong to different projects.

To migrate saved SMTP settings, set `email.encryption` (previously `email_encryption`) to `tls` (formerly `ssl`) if `email_use_ssl` was true, even if `email_use_tls` was also true. Otherwise, choose `starttls` if `email_use_tls` was true or used its default, and `none` if it was false. SMTP remains off unless **Email** is enabled.

## Start the server

1. Install Docker with Compose and check the [GitLab requirements](https://docs.gitlab.com/install/requirements/). Set the external URL to the address users will open, including the port if it is not standard. With Traefik, create the external network and point DNS at the proxy first.
2. Keep `deployment/config/gitlab.rb` beside the Compose file in its `config/` directory. Supply `GITLAB_ROOT_PASSWORD` in the Compose environment. For Authentik, supply `GITLAB_OIDC_CLIENT_SECRET` and register `/users/auth/openid_connect/callback` under your GitLab URL. For SMTP, supply `GITLAB_SMTP_PASSWORD`.
3. From `deployment/`, run `docker compose config --quiet` and then `docker compose up -d`. Allow time for the initial configuration before signing in.

## Run jobs

[Register a Runner](https://docs.gitlab.com/runner/register/) separately. Set `GITLAB_RUNNER_CONFIG_FILE` to the absolute path of its existing `config.toml` on the Runner host. From `deployment/`, run `docker compose -p gitlab-runner -f runner.compose.yaml up -d`. This deployment mounts the host Docker socket; restrict it to trusted jobs on an isolated host.

## Manage GitLab resources

Copy the provider files and only the resources you need into a Terraform working directory. Check the API URL (including `/api/v4/`), group and user IDs, and target project before planning. Supply `GITLAB_TOKEN` for provider authentication and `TF_VAR_webhook_token` if using the project webhook. Run `terraform init` and review `terraform plan`. Protect your state and saved plans because they can contain sensitive values.
