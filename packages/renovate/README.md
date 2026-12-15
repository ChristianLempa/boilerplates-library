---
boilerplates: 2
slug: renovate-compose
name: Renovate
description: Self-hosted Mend Renovate CE worker for GitLab that scans repositories and opens dependency update merge requests.
tags: [traefik]
icon: selfhst:mend-renovate
color: blue
draft: false
---
# Renovate

Self-hosted Mend Renovate CE worker for GitLab that scans repositories and opens dependency update merge requests.

Outputs: [`deployment/`](deployment/).

Choose one deployment variant and keep its companion files beside it.

## Before starting the worker

Review the [Mend Renovate Community Edition documentation](https://docs.renovatebot.com/mend-renovate-ce/), including the terms accepted by `MEND_RNV_ACCEPT_TOS=y`. Obtain a license and a GitLab access token for a dedicated bot account. Limit that account to the repositories you intend to update, especially when enabling autodiscovery.

Supply the credentials and webhook secret through the environment of the deployment command, not the template:

- **Compose:** set `MEND_RNV_LICENSE_KEY`, `MEND_RNV_GITLAB_PAT` and `MEND_RNV_WEBHOOK_SECRET`. From the rendered package, run `docker compose -f deployment/compose.yaml up -d`.
- **Swarm:** set `LICENSE_KEY`, `GIT_TOKEN` and `WEBHOOK_SECRET` on the manager. Run `docker stack deploy -c deployment/swarm.compose.yaml renovate`.

Without Traefik the worker publishes port 8080 by default. With Traefik, attach the proxy to the configured external network and point the hostname at the proxy. Check `/health` on the worker, then configure the GitLab webhook with the same secret used for deployment.
