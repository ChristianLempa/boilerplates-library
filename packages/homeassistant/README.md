---
boilerplates: 2
slug: homeassistant-compose
name: Home Assistant
description: Open-source smart home automation platform that puts local control and privacy first. Supports thousands of devices and integrations.
tags: []
icon: selfhst:home-assistant
color: blue
draft: false
---
# Home Assistant

Open-source smart home automation platform that puts local control and privacy first. Supports thousands of devices and integrations.

Outputs: [`deployment/`](deployment/).

Use a Linux host with Docker Compose, host networking and a free TCP port 8123. Review the privileged container and the read-only `/run/dbus` mount before starting it. If you use a USB radio, check its device path on the host before enabling the optional device mapping.

From `deployment/`, run `docker compose up -d`, then open `http://your-host:8123` to [complete onboarding](https://www.home-assistant.io/getting-started/onboarding/). Back up `deployment/config/` before upgrading; it holds the installation's settings and local account data.
