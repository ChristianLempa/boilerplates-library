---
boilerplates: 2
slug: semaphoreui-compose
name: Semaphore UI
description: Modern web UI for Ansible automation with task scheduling, inventory management, and playbook execution. Ideal for teams who want a user-friendly way to run and monitor Ansible.
tags: [traefik, database]
icon: selfhst:semaphore-ui
color: blue
draft: false
---
# Semaphore UI

Modern web UI for Ansible automation with task scheduling, inventory management, and playbook execution. Ideal for teams who want a user-friendly way to run and monitor Ansible.

Outputs: [`deployment/`](deployment/).

## Start with Docker Compose

1. Choose SQLite for a single instance with a local volume. Keep the database file under `/etc/semaphore` so it survives container replacement. For PostgreSQL or MySQL, choose either the bundled server or a reachable external host with an existing database and user.
2. Supply `SEMAPHORE_ADMIN_PASSWORD` and `SEMAPHORE_ACCESS_KEY_ENCRYPTION` through the deployment environment. Follow the [Semaphore UI documentation](https://docs.semaphoreui.com/) for the encryption key format and back it up separately. Losing the key can make stored access credentials unreadable.
3. For PostgreSQL or MySQL also supply `DATABASE_PASSWORD`. `DATABASE_USER` can override the rendered database username. With Traefik, provide an existing Docker network shared with the proxy and a hostname that resolves to it.
4. From the rendered package, run `docker compose -f deployment/compose.yaml up -d`. Sign in with the configured administrator account at the Traefik hostname or the Docker host's published port (3000 by default).
