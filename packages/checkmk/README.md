---
boilerplates: 2
slug: checkmk-compose
name: Checkmk
description: Checkmk deployment, agent installation, and host registration.
tags: [traefik]
icon: selfhst:checkmk
color: emerald
draft: false
---
# Checkmk

Checkmk deployment, agent installation, and host registration.

Outputs: [`deployment/`](deployment/), [`ansible/`](ansible/).

## Start the monitoring site

Supply `CMK_PASSWORD` in the Docker Compose environment before starting the site. From `deployment/`, run `docker compose config -q` and `docker compose up -d`. With the defaults, open `http://localhost:5000/cmk/`. With Traefik enabled, use the configured hostname instead: the web port is not published directly. Create the external Docker network first and attach Traefik to it.

## Register a host

1. Install the [checkmk.general collection](https://galaxy.ansible.com/ui/repo/published/checkmk/general/) on your Ansible controller. Use a Checkmk automation user with permission to manage hosts and supply its automation secret as `CHECKMK_PASSWORD` on the controller. This is separate from the Compose password.
2. Point both playbooks at the running site. If using the Compose site, match its site ID and set the protocol and server to the reachable endpoint. The playbooks default to HTTPS, while the direct Compose port serves HTTP.
3. Use an existing Checkmk folder. Run `ansible-playbook -i inventory --limit myhost ansible/manage-host.yml`, replacing `inventory` and `myhost` with your inventory and target. Activate the host change in Checkmk.
4. Check that the pinned agent version is available for your site. Run `ansible-playbook -i inventory --limit myhost ansible/install-agent.yml` with privilege escalation available. Limit each run to the host you named; the playbooks use one rendered host identity.
