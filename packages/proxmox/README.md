---
boilerplates: 2
slug: proxmox-provider-terraform
name: Proxmox VE
description: Terraform for Proxmox VMs and containers, plus Packer builds for guest images.
tags: [proxmox, provider, terraform, packer, ubuntu, cloud-init]
icon: selfhst:proxmox
color: orange
draft: false
---
# Proxmox VE

Terraform for Proxmox VMs and containers, Packer builds for guest images, and Ansible for existing guests.

Outputs: [`terraform/`](terraform/), [`packer/`](packer/), [`ansible/`](ansible/).

## Terraform

Keep the provider files with whichever Terraform resources you use. Set the API URL including `/api2/json` and supply `PM_API_TOKEN_ID` and `PM_API_TOKEN_SECRET` to the [Telmate provider](https://registry.terraform.io/providers/Telmate/proxmox/latest/docs) through the Terraform environment. The LXC resource needs a container template on the target node; the QEMU resource clones an existing VM template by name. Check storage and bridge names, then run `terraform init` and inspect `terraform plan` in the rendered `terraform/` directory.

## Packer

Run Packer from one OS-specific directory at a time; keep its `files/` and `http/` assets with the HCL files. Upload the matching ISO to Proxmox and select a node with access to the configured storage pools. The guest must be able to reach Packer's HTTP interface for unattended installs. Use an isolated build network: the installer can receive sensitive data over HTTP.

Supply `PKR_VAR_proxmox_api_token_secret` and `PKR_VAR_ssh_password` in the build environment. The token ID is the public identifier, not the secret. Run `packer init .` and `packer validate .` before `packer build .`. Review the boot commands for your ISO; the Talos build boots an Arch Linux ISO to write the selected [Image Factory](https://factory.talos.dev/) image.

For Ubuntu 24.04 and 26.04, each image's **Admin Username** sets the default for Packer's `ssh_username`. Overriding `ssh_username` in Packer changes both the account cloud-init creates and the SSH login Packer uses. Supply `ssh_password` and its matching `admin_password_hash` through Packer.

## Ansible

`ansible/qemu-guest-agent.yml` installs and starts the QEMU guest agent inside Debian and Ubuntu VMs. Put those VMs, not the hypervisors, in your Ansible inventory's `proxmox_guests` group. Enable [QEMU Guest Agent](https://pve.proxmox.com/wiki/Qemu-guest-agent) in the VM's Proxmox options first and stop/start the VM if the channel is not yet present. After running the playbook, check host-to-guest communication from Proxmox with `qm agent <vmid> ping`.
