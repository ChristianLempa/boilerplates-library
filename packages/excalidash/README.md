---
boilerplates:
  slug: excalidash
  name: ExcaliDash
  description: Self-host a collaborative Excalidraw workspace with SQLite, local accounts or OpenID Connect on Docker Compose, Swarm or Kubernetes.
  tags: [docker, swarm, kubernetes, traefik, oidc]
  icon: selfhst:excalidash-light
  color: violet
  draft: true
---
# ExcaliDash

Choose **one** deployment below. Keep the frontend and backend on the same release. Only the frontend serves users: its nginx proxy forwards `/api/` and `/socket.io/` to the backend. Keep a single SQLite writer; live collaboration also uses in-memory room state.

## Before you start

- Prepare independent, random JWT and CSRF signing secrets and an API key pepper in your secret manager (at least 32 random bytes each, encoded as text). Keep them stable. Changing the pepper invalidates API keys. The backend also saves signing secrets on disk, so protect the entire data volume and its backups.
- Keep access private through first sign-in. For HTTPS, point DNS at your proxy, preserve `Host`, sanitize forwarded headers, set `X-Forwarded-Proto`, allow WebSocket upgrades and support 50 MiB requests. The routed configurations trust one proxy hop. Use a dedicated proxy network or namespace; other clients on it could skip proxy middleware. Never publish port 8000.
- With local login, choose **Enable Authentication** if prompted and use the one-time **BOOTSTRAP SETUP** code from private backend logs to create the administrator. Local self-registration starts closed on a new database. Manage accounts and registration in **Admin**; this setting persists in SQLite, not in an environment variable.
- For [OIDC](https://excalidash.xyz/guides/excalidraw-oidc-sso), register a confidential client with the exact HTTPS browser origin plus `/api/auth/oidc/callback`. Use the issuer URL as advertised and require a verified email in the signed ID token. Restrict application access at the provider: just-in-time creation is separate from local signup, and admin groups assign roles, not admission. Members outside the configured admin groups lose admin rights on OIDC login.
- Start in hybrid mode to retain a local administrator while testing the provider. Enforced mode disables local sign-in and signup. Before enforcing it, verify an administrator can log in via OIDC. For a fresh OIDC-only install, enable provisioning and map a verified admin group. Alternatively restrict the client to the intended administrator before temporarily enabling first-user admin. Without either, the first account is **not** an administrator. Check the Admin provisioning override on existing instances.

## Docker Compose

Use [docker/compose.yaml](docker/compose.yaml) with Compose v2. Supply `EXCALIDASH_JWT_SECRET`, `EXCALIDASH_CSRF_SECRET`, `EXCALIDASH_API_KEY_HASH_PEPPER` and, for OIDC, `EXCALIDASH_OIDC_CLIENT_SECRET` in the deployment environment. Named volumes need no preparation. For bind mounts, create `prisma/` and `uploads/` below the selected base path, owned by UID/GID `1001:1001`.

From `docker/`, run `docker compose config --quiet`, `docker compose up -d` and `docker compose ps`. Open `http://localhost:6767` with the selected loopback port. With Traefik, attach the proxy to the configured external bridge and open the HTTPS hostname instead. For OIDC without Traefik, terminate HTTPS at your own proxy on the same host and forward the configured public URL to the loopback port.

## Docker Swarm

Use [docker/swarm.compose.yaml](docker/swarm.compose.yaml) on a manager. Pin the backend to the storage node by hostname or label exactly one node `excalidash.data=true`. Prepare bind directories there if selected. Create external Swarm secrets named after the service with suffixes `-jwt`, `-csrf`, `-pepper` and, with OIDC, `-oidc`.

Attach Traefik's Swarm provider to the external overlay. Without Traefik, attach your own HTTPS proxy to the selected proxy overlay and forward to `<< service_name >>-frontend:8080`. Use `public_url` for OIDC; for local accounts only, export `EXCALIDASH_SWARM_URL` on the manager with the HTTPS origin, without a trailing slash. Swarm cannot bind to loopback, so the stack publishes no ports.

From `docker/`, run `docker stack config -c swarm.compose.yaml >/dev/null`, then `docker stack deploy -c swarm.compose.yaml excalidash` and `docker stack services excalidash`. Confirm one running task per service.

## Kubernetes

Use [kubernetes/](kubernetes/) with a NetworkPolicy-capable CNI and a ReadWriteOnce StorageClass supporting `fsGroup` and SQLite file locking. Run `kubectl apply -f kubernetes/namespace.yaml`. Provision the existing application Secret (default `excalidash-auth`) in that namespace with keys `JWT_SECRET`, `CSRF_SECRET`, `API_KEY_HASH_PEPPER` and, for OIDC, `OIDC_CLIENT_SECRET`.

Set the proxy namespace to the actual controller namespace. With Ingress TLS, provide the named TLS Secret or select a cert-manager ClusterIssuer. OIDC requires TLS; without Ingress, route the public HTTPS origin through a trusted proxy in the selected namespace to the frontend Service on 8080.

Run `kubectl apply -f kubernetes/` and check `kubectl -n excalidash get pods,pvc,svc,ingress` using your namespace. For local sign-in without Ingress, run `kubectl -n excalidash port-forward svc/excalidash-frontend 6767:8080` with your names and open `http://localhost:6767`. Restart the backend Deployment after changing ConfigMap or Secret values.

## Verify and back up

Check `/api/health` through the frontend for `database: ok`. Save a drawing with an image, reopen it after a restart and test live edits in a second authorized session. Stop the writer before copying both `prisma/` and `uploads/`; local drawing images are stored in SQLite. Never share the same writable data across deployments.

See the [upstream Docker guide](https://excalidash.xyz/deploy/docker), [Kubernetes guidance](https://excalidash.xyz/deploy/kubernetes-proxmox-unraid), [account settings](https://excalidash.xyz/guide/authentication) and [environment reference](https://excalidash.xyz/reference/environment).
