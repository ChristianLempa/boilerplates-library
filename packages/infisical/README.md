---
boilerplates:
  slug: infisical
  name: Infisical
  description: Open-source secrets management platform for teams and homelabs, including PostgreSQL, Redis, SMTP, and Traefik-friendly Docker Compose configuration.
  tags: [secrets, postgresql, redis, traefik, kubernetes, helm, infisical, cli, apt, ansible]
  icon: selfhst:infisical
  color: default
  draft: false
---
# Infisical

Open-source secrets management platform for teams and homelabs, including PostgreSQL, Redis, SMTP, and Traefik-friendly Docker Compose configuration.

Outputs: [`docker/`](docker/), [`helm-release/`](helm-release/), [`ansible/`](ansible/).

Choose Compose or Helm for the server. The Ansible playbook installs only the client CLI on Debian or Ubuntu.

If you enable SMTP, enter the relay login as `email.username` when generating the files. Both Compose and Helm use this username. Supply `SMTP_PASSWORD` separately at deployment through the Compose environment or the Kubernetes application Secret.

## Docker Compose

1. Set the site URL to the address clients will use. For Traefik, connect the proxy to the configured external Docker network first. Otherwise, check the published HTTP port.
2. Supply `ENCRYPTION_KEY`, `AUTH_SECRET`, `DB_CONNECTION_URI` and `REDIS_URL` through the deployment environment. Keep the encryption key stable across upgrades and backups. For the bundled services, also set `POSTGRES_PASSWORD` and `REDIS_PASSWORD`; the connection URLs must use matching credentials and the Compose service names (by default `infisical_postgres` and `infisical_redis`).
3. From `docker/`, run `docker compose config --quiet`, then `docker compose up -d`. Check the health status with `docker compose ps`.

## Helm

Use the chart, repository and version in [`helm-release/values.yaml`](helm-release/values.yaml). Provision PostgreSQL and Redis separately. Create the referenced Secrets in the release namespace before installing: the application Secret needs the encryption and authentication keys and Redis connection URL; the database Secret needs `DB_CONNECTION_URI`. Check the ingress class, DNS and TLS settings, then pass the rendered values file to Helm with `-f`. Start with one replica.

## CLI only

Review the upstream repository setup script before running `ansible-playbook -i inventory ansible/cli.yml`. The playbook needs privilege escalation and targets every host in the inventory; use `--limit` to narrow the selection.
