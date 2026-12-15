---
boilerplates: 2
slug: homepage-compose
name: Homepage
description: Modern, fully static, fast application dashboard with integrations for over 100 services and translations into multiple languages.
tags: [traefik, volume_modes]
icon: selfhst:homepage
color: blue
draft: false
---
# Homepage

Modern, fully static, fast application dashboard with integrations for over 100 services and translations into multiple languages.

Outputs: [`deployment/`](deployment/).

Choose one deployment variant and keep its companion files beside it.

1. Prepare storage for `config`, `images` and `icons`. Local volumes stay on one Docker host. For bind mounts, create those directories under the service name in the mount path. For NFS, supply the server and export path and create the three directories there. Make sure every eligible Swarm node can access the same data.
2. For Traefik, connect the proxy to the external network first and point the chosen hostname at it. Without Traefik, Homepage accepts `localhost` and `127.0.0.1` with the published port. To access it remotely, add the exact host and port to `HOMEPAGE_ALLOWED_HOSTS` before starting.
3. From `deployment/`, run `docker compose up -d` or, on a Swarm manager, `docker stack deploy -c swarm.compose.yaml homepage`. With the defaults, open `http://localhost:3000` on the Docker host.

Edit the [Homepage configuration](https://gethomepage.dev/configs/) mounted at `/app/config` to add services. Keep integration credentials out of the generated files.
