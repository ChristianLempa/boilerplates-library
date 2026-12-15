---
boilerplates: 2
slug: crowdsec-compose
name: CrowdSec
description: Standalone CrowdSec Security Engine deployment for a single Docker host, with host and reverse-proxy log acquisition, optional AppSec exposure, and console or bouncer enrollment placeholders.
tags: [security, logging, traefik]
icon: selfhst:crowdsec
color: blue
draft: true
---
# CrowdSec

Standalone CrowdSec Security Engine deployment for a single Docker host, with host and reverse-proxy log acquisition, optional AppSec exposure, and console or bouncer enrollment placeholders.

Outputs: [`deployment/`](deployment/).

## Set up the engine

1. On a Linux host with Docker Compose, keep `deployment/config/` beside `compose.yaml`. Check that the selected logs exist. Host acquisition expects `/var/log/auth.log` and `/var/log/syslog`; for Traefik, choose either a mounted access log or container output to avoid duplicates.
2. If using Docker acquisition, match the socket's group ID and restrict access to the host. A read-only socket mount still permits Docker API calls. Create the shared network first if you selected an external Traefik network.
3. Supply `ENROLL_KEY` for console enrollment and `BOUNCER_KEY_TRAEFIK` for bouncer registration through the Compose environment only when those features are enabled. Configure the Traefik bouncer separately with the matching key. Keep the Local API and AppSec ports private.
4. From `deployment/`, run `docker compose up -d`, then `docker compose exec <service> cscli metrics` with your service name to check log acquisition. See the [CrowdSec Docker guide](https://docs.crowdsec.net/u/getting_started/installation/docker/) for further setup.

To migrate saved values, join `collections_core` and `collections_extra` with a space in `collections`. If the extra list was empty, use only the core list. AppSec still adds its own collections automatically.
