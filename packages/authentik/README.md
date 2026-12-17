---
boilerplates:
  slug: authentik
  name: Authentik
  description: Open-source Identity Provider (IdP) that supports OAuth2, SAML, LDAP, and SCIM for single sign-on and user authentication across your applications.
  tags: [traefik, volume]
  icon: selfhst:authentik
  color: orange
  draft: false
---
# Authentik

Open-source Identity Provider (IdP) that supports OAuth2, SAML, LDAP, and SCIM for single sign-on and user authentication across your applications.

Outputs: [`docker/`](docker/), [`helm-release/`](helm-release/).

Choose one deployment variant and keep its companion files beside it.

## Docker Compose

Set `AUTHENTIK_SECRET_KEY` and `DATABASE_PASSWORD` in the deployment environment. Keep the secret key stable across restarts. If enabled, initial bootstrap also needs `AUTHENTIK_BOOTSTRAP_PASSWORD` and SMTP needs `EMAIL_PASSWORD`. For external PostgreSQL, create the database and user first and supply a hostname reachable from both the server and worker.

Review the worker's root access to the Docker socket. If using Traefik, attach the proxy to the configured external Docker network before starting the stack. Otherwise, the default host ports are 8000 for HTTP and 8443 for HTTPS. Start with `docker compose -f docker/compose.yaml up -d` and follow the [Compose setup guide](https://docs.goauthentik.io/install-config/install/docker-compose/).

For Compose, set `email.encryption` to `starttls` to upgrade the SMTP connection, `tls` for implicit TLS (formerly `ssl`), or `none` for unencrypted SMTP. Match the port to your server. If migrating an older `tls` setting that did not enable encryption, review it before reuse. For Helm, enable `email.helm_enabled` separately. Set `email.helm_encryption` to `starttls` for the former `helm_email.use_tls` switch, or `none` for no encryption.

## Kubernetes

Create the runtime Secret in the release namespace with `AUTHENTIK_SECRET_KEY`, `AUTHENTIK_POSTGRESQL__PASSWORD` and, for authenticated SMTP, `AUTHENTIK_EMAIL__PASSWORD`. The bundled PostgreSQL chart needs a Secret containing the same database password under `AUTHENTIK_POSTGRESQL__PASSWORD` and a separate `postgres-password` entry. Both Secret names default to `authentik-runtime`.

Use the repository and chart version in [`helm-release/values.yaml`](helm-release/values.yaml) with the [Helm installation guide](https://docs.goauthentik.io/install-config/install/kubernetes/). Pass `-f helm-release/values.yaml` to Helm. For Traefik ingress with TLS, provide the certificate Secret or configure cert-manager with an existing ClusterIssuer.
