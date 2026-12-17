---
boilerplates:
  slug: homeassistant
  name: Home Assistant
  description: Open-source smart home automation platform that puts local control and privacy first. Supports thousands of devices and integrations.
  tags: []
  icon: simple-icons:homeassistant
  color: sky
  draft: false
---
# Home Assistant

Open-source smart home automation platform that puts local control and privacy first. Supports thousands of devices and integrations.

Outputs: [`docker/`](docker/).

Use a Linux host with Docker Compose, host networking and a free TCP port 8123. Review the privileged container and the read-only `/run/dbus` mount before starting it. If you use a USB radio, check its device path on the host before enabling the optional device mapping.

From `docker/`, run `docker compose up -d`, then open `http://your-host:8123` to [complete onboarding](https://www.home-assistant.io/getting-started/onboarding/). Back up `docker/config/` before upgrading; it holds the installation's settings and local account data.
