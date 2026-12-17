---
boilerplates:
  slug: pgadmin
  name: PgAdmin 4
  description: Manage PostgreSQL with pgAdmin 4 on Docker Compose or Swarm, with optional Traefik HTTPS and OpenID Connect.
  tags: [docker, swarm, pgadmin, postgresql, database, traefik, oidc]
  icon: selfhst:pgadmin
  color: blue
  draft: true
---
# pgAdmin 4

Manage an existing PostgreSQL server from a browser. Choose Compose or Swarm and keep [`docker/config_local.py`](docker/config_local.py) beside the deployment file. The optional [`docker/servers.json`](docker/servers.json) registers one connection; this package doesn't run PostgreSQL.

## Prepare

- Set `PGADMIN_DEFAULT_EMAIL` to a valid administrator email address in the deployment environment. The initial local login is created only on empty storage. Changing the bootstrap credentials later won't reset it. Password recovery by email is off.
- Back up `/var/lib/pgadmin` before upgrades. It holds accounts, server definitions, sessions and user files. Use the named volume or prepare a writable bind directory owned by `5050:0`. Make the read-only companion files readable by UID 5050. Never run two instances against the same directory.
- To connect by container name, set `network.database_network` to an existing network shared with PostgreSQL. Otherwise use a host reachable from inside pgAdmin, not `localhost`. Only attach trusted networks: peers can reach pgAdmin directly on port 5050.

## Docker Compose

Supply `PGADMIN_DEFAULT_PASSWORD` through the deployment environment and, if using OpenID Connect, `PGADMIN_OIDC_CLIENT_SECRET`. Run from the generated package root:

```sh
docker compose -f docker/compose.yaml config --quiet
docker compose -f docker/compose.yaml up -d
docker compose -f docker/compose.yaml ps
```

Without Traefik, open `http://127.0.0.1:5050` on the host (adjust `network.http_port` if changed). After editing a companion file, recreate the container with `up -d --force-recreate`.

## Docker Swarm

On a manager, provision an external secret named `pgadmin-password` and, for OpenID Connect, `pgadmin-oidc-client-secret`. Set `swarm.node_hostname` on multi-node swarms to keep the single task with its data. Increment `swarm.config_revision` before redeploying changed companion files because [Swarm configs](https://docs.docker.com/engine/swarm/configs/) are immutable.

```sh
docker stack config -c docker/swarm.compose.yaml >/dev/null
docker stack deploy -c docker/swarm.compose.yaml pgadmin
docker stack services pgadmin
```

By default Swarm only serves HTTP inside its overlay network. Prefer Traefik for browser access. If you enable `network.swarm_publish_http`, restrict `network.swarm_http_port` at the firewall first: Swarm publishes plain HTTP on **all interfaces of the task node**, not just loopback.

## HTTPS and sign-in

Enable Traefik with an existing shared network (overlay for Swarm), a DNS name pointing at Traefik and an HTTPS entrypoint on port 443. Provide an existing certificate or set the certificate resolver. The router uses the [Docker](https://doc.traefik.io/traefik/reference/routing-configuration/other-providers/docker/) or [Swarm](https://doc.traefik.io/traefik/reference/routing-configuration/other-providers/swarm/) provider, trusts one proxy and publishes no host port. Use the HTTPS hostname to reach pgAdmin.

For optional [OpenID Connect](https://www.pgadmin.org/docs/pgadmin4/pgadmin-4-9.20/oauth2.html), enable Traefik first. Register a confidential authorization-code client with S256 PKCE, `openid email profile` scopes and the exact callback `<% if traefik.enabled %>https://<< traefik.hostname >>/oauth2/authorize<% else %>https://pgadmin.example.org/oauth2/authorize<% endif %>`. Set the client ID and full HTTPS discovery URL. Restrict client access at the provider before enabling automatic account creation. Otherwise sign in locally first, then add an `oauth2` account under **User Management** with the user's `sub` claim as the username. The local administrator remains separate.

## Connect to PostgreSQL

Check that `/misc/ping` returns `PING`, then sign in. With `server.enabled`, the [server definition](https://www.pgadmin.org/docs/pgadmin4/pgadmin-4-9.20/import_export_servers.html) is imported for the local administrator only on first initialization. For existing accounts, register or edit the connection in pgAdmin instead. Enter the database password when connecting; saving it is disabled. `verify-full` checks the hostname against a certificate signed by a system-trusted CA. `require` encrypts without verifying the hostname; `prefer` can fall back to plaintext and `disable` uses plaintext.

See the [container deployment guide](https://www.pgadmin.org/docs/pgadmin4/pgadmin-4-9.20/container_deployment.html) for storage, startup and reverse proxy behavior.
