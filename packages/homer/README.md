---
boilerplates:
  slug: homer
  name: Homer
  description: Simple static homepage for your server to keep your services on hand, configured through a single YAML file.
  tags: [traefik, authentik]
  icon: selfhst:homer-light
  color: fuchsia
  draft: false
---
# Homer

Simple static homepage for your server to keep your services on hand, configured through a single YAML file.

Outputs: [`docker/`](docker/).

Choose one deployment variant and keep its companion files beside it.

Edit [`docker/assets/config.yml`](docker/assets/config.yml) to add your links under `services`. Uncomment the sample `items` list to start, and place any custom icons in `docker/assets/`. The [Homer configuration guide](https://github.com/bastienwirtz/homer/blob/main/docs/configuration.md) describes the available cards.

- **Compose:** From `docker/`, run `docker compose up -d`. With the default settings, open `http://localhost:8080`.
- **Swarm:** Make the same `assets/` directory available at the same absolute path on every eligible node, or pin the replica to the node holding the files. From `docker/` on a manager, run `docker stack deploy -c swarm.compose.yaml homer`. Direct access uses a host port, so only one task per node can bind that port.
- **Traefik:** Create the external proxy network and direct DNS to Traefik before deploying. The Swarm variant can attach an existing Authentik middleware to the routers. Configure the middleware in Traefik first; the Compose variant does not add authentication.
