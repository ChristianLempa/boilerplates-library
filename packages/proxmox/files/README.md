# Proxmox VE

Terraform for Proxmox VMs and containers, Packer builds for guest images, and Ansible for existing guests.

Outputs: [`terraform/`](terraform/), [`packer/`](packer/), [`ansible/`](ansible/).

Keep the provider files with whichever Terraform resources you use. Run Packer from one OS-specific directory at a time; keep its `files/` and `http/` assets with the HCL files.

`ansible/qemu-guest-agent.yml` installs and starts the QEMU guest agent inside Debian and Ubuntu VMs. Put those VMs, not the hypervisors, in your Ansible inventory's `proxmox_guests` group. Enable [QEMU Guest Agent](https://pve.proxmox.com/wiki/Qemu-guest-agent) in the VM's Proxmox options first and stop/start the VM if the channel is not yet present. After running the playbook, check host-to-guest communication from Proxmox with `qm agent <vmid> ping`.
