---
boilerplates: 2
slug: docker-install-ubuntu-ansible
name: Docker Engine
description: Install and configure Docker Engine, manage TLS and networks, and run cleanup or volume backups.
tags: [docker, cleanup, prune, maintenance, daemon, config, network, macvlan, ipvlan, backup, volume, container, bash]
icon: simple-icons:docker
color: blue
draft: true
---
# Docker Engine

Install and configure Docker Engine, manage TLS and networks, and run cleanup or volume backups.

Outputs: [`ansible/`](ansible/), [`scripts/`](scripts/).

Run only the playbook for your task. The cleanup and network playbooks each keep their collection requirements next to the playbook. Review the prune options before running cleanup.

## Choose a playbook

Use an Ansible inventory with privilege escalation on the target hosts. The plays target `all`, so limit each run to the intended hosts.

- **Install:** `ansible-playbook -i inventory ansible/install-ubuntu.yml --limit docker_hosts` installs from Docker's Ubuntu repository and removes conflicting packages. Membership in the Docker group grants root-level access.
- **Configure:** Review the existing daemon configuration before running `ansible/daemon-config.yml`. It replaces the file and restarts Docker on changes by default.
- **Enable TLS:** Set the CA common name and use an empty certificate directory. Run `ansible/certs.yml` with OpenSSL on the host before `ansible/certs-enable.yml`. The second play updates the systemd unit and restarts Docker. Protect private keys on the host and restrict access to TCP port 2376.
- **Network or cleanup:** Install `community.docker` with `ansible-galaxy collection install -r ansible/network/requirements.yml` or the matching cleanup requirements. Even with optional pruning off, cleanup removes dangling images. Back up data before pruning volumes.

## Back up a mounted path

On a host with Bash and Docker access, run `bash scripts/backup-volume.sh --container app --path /config --dry-run` first. Choose a path in a mounted volume, not the container's writable layer. Check the planned destination and available space, then omit `--dry-run` to write the archive. Use `--stop-container` if the application must be stopped for a consistent backup and `--retention-days 0` to keep all archives.
