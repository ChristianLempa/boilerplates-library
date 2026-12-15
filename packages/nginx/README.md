---
boilerplates: 2
slug: nginx-compose
name: Nginx
description: High-performance web server, reverse proxy, and load balancer known for stability, low resource consumption, and simple configuration.
tags: [traefik]
icon: simple-icons:nginx
color: emerald
draft: false
---
# Nginx

High-performance web server, reverse proxy, and load balancer known for stability, low resource consumption, and simple configuration.

Outputs: [`deployment/`](deployment/).

Choose one deployment variant and keep its companion files beside it.

Stock Nginx listens only on HTTP. Traefik can still terminate HTTPS and forward to that listener. If you supply a custom Nginx TLS listener, keep its port mapping in your deployment configuration.

The image serves its own welcome page by default. To serve the included page instead, edit [`data/index.html`](deployment/data/index.html) and uncomment the `volumes` block in your chosen file. It mounts both the site and [`config/default.conf`](deployment/config/default.conf) read-only. For Swarm, use absolute bind paths and make the files available on every eligible node.

From the rendered `deployment/` directory, run `docker compose up -d` or, on a Swarm manager, `docker stack deploy -c swarm.compose.yaml nginx`. With the defaults, open `http://localhost:8080` on a host running Nginx. Swarm publishes the port in host mode, so only one task per node can bind that port.

When using Traefik, connect it to the external network first and point the site's DNS record at the proxy. The service no longer publishes a host port. For HTTPS, specify your certificate resolver and the TLS entrypoint for the chosen variant.
