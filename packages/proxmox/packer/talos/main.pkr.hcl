source "proxmox-iso" "<< talos_packer_source_name | default('pkr-talos') >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  node                 = "<< proxmox_node >>"
  vm_name              = "<< talos_vm_name | default('pkr-talos') >>"
  template_description = "<< talos_template_description | default('Talos Linux nocloud template') >>"

  iso_file         = "<< talos_iso_file | default('local:iso/archlinux-x86_64.iso') >>"
  iso_storage_pool = "<< iso_storage_pool >>"
  unmount_iso      = true
  qemu_agent       = true

  scsi_controller = "virtio-scsi-pci"

  cores   = "<< packer_cpu_cores if packer_cpu_cores != '' else '2' >>"
  sockets = "<< cpu_sockets >>"
  memory  = "<< memory >>"

  cloud_init              = true
  cloud_init_storage_pool = "<< cloud_init_storage_pool >>"

  vga {
    type = "virtio"
  }

  disks {
    disk_size    = "<< disk_size >>"
    format       = "raw"
    storage_pool = "<< disk_storage_pool >>"
    type         = "virtio"
  }

  network_adapters {
    model    = "virtio"
    bridge   = "<< network_bridge >>"
    firewall = "false"
  }

  boot_command = [
    "<enter><wait10>",
    "passwd<enter><wait>",
    "${var.ssh_password}<enter><wait>",
    "${var.ssh_password}<enter><wait>",
    "systemctl start sshd<enter><wait>"
  ]

  boot           = "c"
  boot_wait      = "<< talos_boot_wait | default('5s') >>"
  communicator   = "ssh"
  http_directory = "http"
  http_interface = var.http_interface

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< talos_ssh_timeout | default('5m') >>"
  ssh_pty                = true
  ssh_handshake_attempts = 30
}

build {
  name = "<< talos_packer_source_name >>"
  sources = ["source.proxmox-iso.<< talos_packer_source_name >>"]

  provisioner "shell" {
    inline = [
      "set -eux",
      "pacman -Sy --noconfirm curl xz",
      <## Talos Image Factory schematic ID. Replace the vanilla schematic to include custom extensions. ##>
      <% input talos_schematic_id | default("376567988ad370138ad8b2698212366e86bc73f19f97d8019bb6a486136a8047") %>
      <% input talos_version | default("v1.10.4") %>
      <% input talos_arch | default("amd64") %>
      "curl -L 'https://factory.talos.dev/image/<< talos_schematic_id >>/<< talos_version >>/metal-<< talos_arch >>.raw.xz' -o /tmp/talos.raw.xz",
      "xz -d -c /tmp/talos.raw.xz | dd of=/dev/vda bs=4M status=progress conv=fsync",
      "sync"
    ]
  }
}
