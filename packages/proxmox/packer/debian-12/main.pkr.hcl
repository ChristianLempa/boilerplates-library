source "proxmox-iso" "<< debian_12.source_name | default('pkr-debian-12') >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  <## Node used for Packer builds. It must have access to the selected ISO and disk storage.
  @label Packer target node
  @example prx-prod-1
  ##>
  <% input packer.node %>
  node                 = "<< packer.node >>"
  vm_name              = "<< debian_12.vm_name | default('pkr-debian-12') >>"
  template_description = "<< debian_12.template_description | default('Debian 12 (Bookworm)') >>"

  iso_file         = "<< debian_12.iso_file | default('local:iso/debian-12.11.0-amd64-netinst.iso') >>"
  iso_storage_pool = "<< storage.iso_pool | default('local') >>"
  unmount_iso      = true
  qemu_agent       = true

  scsi_controller = "virtio-scsi-pci"

  <## CPU cores per socket. Leave blank for one core on Ubuntu and two on the other builds.
  @example 2
  ##>
  <% input resources.packer_cpu_cores | default("") %>

  cores   = "<< resources.packer_cpu_cores if resources.packer_cpu_cores != '' else '2' >>"
  sockets = "<< int(resources.packer_cpu_sockets) | default(1) | min(1) >>"
  <## RAM assigned to each Packer build.
  @label Packer memory
  @unit MiB
  ##>
  memory  = "<< int(resources.packer_memory_mb) | default(2048) | min(1) >>"

  cloud_init              = true
  cloud_init_storage_pool = "<< storage.cloud_init_pool | default('rbd') >>"

  vga {
    type = "virtio"
  }

  disks {
    disk_size    = "<< storage.packer_disk_size | default('20G') >>"
    format       = "raw"
    storage_pool = "<< storage.disk_pool | default('rbd') >>"
    type         = "virtio"
  }

  network_adapters {
    model    = "virtio"
    bridge   = "<< network.packer_bridge | default('vmbr1') >>"
    firewall = "false"
  }

  boot_command = [
    "<esc><wait>",
    "install <wait>",
    "auto=true <wait>",
    "priority=critical <wait>",
    "debconf/priority=critical <wait>",
    "preseed/url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/preseed.cfg <wait>",
    "debian-installer=en_US.UTF-8 <wait>",
    "locale=<< locale >> <wait>",
    "keyboard-configuration/xkb-keymap=<< keyboard_layout >> <wait>",
    "net.ifnames=0 <wait>",
    "--- <wait>",
    "<enter><wait>"
  ]

  boot           = "c"
  boot_wait      = "<< debian_12.boot_wait | default('10s') >>"
  communicator   = "ssh"
  http_content = {
    "preseed.cfg" = templatefile("${path.root}/http/preseed.cfg.pkrtpl", { ssh_password = var.ssh_password })
  }
  http_interface = var.http_interface

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< debian_12.ssh_timeout | default('35m') >>"
  ssh_pty                = true
  ssh_handshake_attempts = 15
}

build {
  name = "<< debian_12.source_name >>"
  sources = ["source.proxmox-iso.<< debian_12.source_name >>"]

  provisioner "shell" {
    inline = [
      "while [ ! -f /var/lib/cloud/instance/boot-finished ]; do echo waiting; sleep 1; done || true",
      "sudo apt-get -y clean",
      "sudo cloud-init clean || true",
      "sudo rm -f /etc/ssh/ssh_host_*",
      "sudo truncate -s 0 /etc/machine-id",
      "sudo sync"
    ]
  }
}
