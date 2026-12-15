---
boilerplates: 2
slug: k3sup-k3s-cluster-ansible
name: K3s
description: Bootstrap a K3s cluster with k3sup and configure it with Ansible after installation.
tags: [kubernetes, k3s, k3sup, bootstrap, postinstall, helm, homelab]
icon: simple-icons:kubernetes
color: blue
draft: true
---
# K3s

Bootstrap a K3s cluster with k3sup and configure it with Ansible after installation.

Outputs: [`ansible/`](ansible/).

Use the bootstrap playbook to create the cluster; use the post-install playbook once it is reachable.

Turn off **Fetch Kubeconfig** to reuse the existing file at **Local Kubeconfig**. The post-install playbook then skips the kubeconfig source-host check.

The generated post-install switches, ACME email, and cert-manager, Longhorn, and Traefik namespaces are defaults. Ansible overrides take precedence: extra vars first, then vars files, then inventory. Use the names in the playbook, such as `cert_manager_acme_email` and `longhorn_install_enabled`. The playbook keeps the tasks available so you can enable them at runtime. Longhorn node preparation and chart installation can be run separately, as can cert-manager installation and ClusterIssuer creation.

## Prepare the control machine

- Install Ansible, the `community.general` and `kubernetes.core` collections, and the Kubernetes Python client. Install Helm for chart operations. Provide `k3sup` locally or enable its installation in the bootstrap playbook.
- Set up SSH and privilege escalation for the inventory hosts. Match the first server and agent pattern to your inventory. Longhorn node preparation uses APT and systemd.
- Review the server arguments before installing. The supplied `--write-kubeconfig-mode 644` makes the admin kubeconfig readable by other users on the server. Use `600` on a shared host. Protect every local and remote copy of the kubeconfig.

## Run the playbooks

1. Run `ansible-playbook -i inventory ansible/bootstrap.yml`. Check the resulting context and node readiness with `kubectl --kubeconfig <path> get nodes`.
2. For post-install, check the API endpoint and the source inventory host. When reusing the bootstrap kubeconfig, set the post-install path explicitly: the two local paths differ by default.
3. Review which add-ons K3s already provides. For a Cloudflare DNS-01 ClusterIssuer, provision the referenced API token Secret in cert-manager's cluster resource namespace and supply the ACME email. Protect the Traefik dashboard with authentication middleware before exposing it.
4. Run `ansible-playbook -i inventory ansible/postinstall.yml`. Keep any sensitive Ansible variables in an external encrypted vars file, not in the generated playbooks.
