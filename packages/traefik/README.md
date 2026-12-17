---
boilerplates:
  slug: traefik
  name: "Traefik"
  description: "Traefik deployment variants and Kubernetes route and middleware examples."
  tags: ["reverse-proxy", "traefik"]
  icon: "devicon:traefikproxy"
  color: "cyan"
  draft: true
---
# Traefik

Traefik deployment variants and Kubernetes route and middleware examples.

Outputs: [`docker/`](docker/), [`helm-release/`](helm-release/), [`kubernetes/`](kubernetes/).

Choose Compose, Swarm, or Helm to install Traefik. Apply individual Kubernetes examples only after installing the Traefik CRDs. The generic middleware example and dedicated examples are alternatives.

`docker/whoami.compose.yaml` is a separate smoke-test app. Connect it to the same external Docker network as Traefik and use entrypoint and resolver names that exist on your proxy.

## Choose a deployment

- **Compose:** From `docker/`, run `docker compose up -d`. The default proxy network is `proxy`, while Whoami expects `traefik` by default. Match the names before starting Whoami with `docker compose -p whoami -f whoami.compose.yaml up -d`. Point its hostname at the proxy and open it to inspect the forwarded request.
- **Swarm:** From a manager, prepare the overlay network if external and deploy with `docker stack deploy -c docker/swarm.compose.yaml traefik`. The service needs a manager's Docker socket. For local certificate storage, pin the task to the manager that holds the data.
- **Helm:** Use the chart, repository and version in `helm-release/values.yaml` with Helm's `-f` option. For a dashboard route, configure its hostname and provision the named authentication middleware and TLS Secret in the release namespace.

## Certificates and access

For [ACME DNS challenges](https://doc.traefik.io/traefik/https/acme/), give the selected provider access to the DNS zone. Supply the environment variables referenced in the rendered Compose file, or create the external Docker secrets named in the Swarm file before deploying. Keep `acme.json` persistent and private. Use one replica in replicated mode when Traefik manages ACME certificates; concurrent writers cannot share that file safely.

The Compose and Swarm dashboard option publishes an unauthenticated API. Leave it disabled on untrusted networks. For Kubernetes, use only the routes and middleware you need. Check the entrypoints and backend Services first; BasicAuth expects a separate Kubernetes Secret containing htpasswd-formatted users, and ForwardAuth needs a reachable authentication endpoint.
