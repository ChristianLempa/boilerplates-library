source "proxmox-iso" "<< nixos.source_name | default('pkr-nixos') >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  node                 = "<< packer.node >>"
  vm_name              = "<< nixos.vm_name | default('pkr-nixos') >>"
  template_description = "<< nixos.template_description | default('NixOS template') >>"

  iso_file         = "<< nixos.iso_file | default('local:iso/nixos-minimal-x86_64-linux.iso') >>"
  iso_storage_pool = "<< storage.iso_pool >>"
  unmount_iso      = true
  qemu_agent       = true

  scsi_controller = "virtio-scsi-pci"

  cores   = "<< resources.packer_cpu_cores if resources.packer_cpu_cores != '' else '2' >>"
  sockets = "<< resources.packer_cpu_sockets >>"
  memory  = "<< resources.packer_memory_mb >>"

  cloud_init              = true
  cloud_init_storage_pool = "<< storage.cloud_init_pool >>"

  vga {
    type = "virtio"
  }

  disks {
    disk_size    = "<< storage.packer_disk_size >>"
    format       = "raw"
    storage_pool = "<< storage.disk_pool >>"
    type         = "virtio"
  }

  network_adapters {
    model    = "virtio"
    bridge   = "<< network.packer_bridge >>"
    firewall = "false"
  }

  boot_command = [
    "<enter><wait10>",
    "sudo passwd nixos<enter><wait>",
    "${var.ssh_password}<enter><wait>",
    "${var.ssh_password}<enter><wait>",
    "sudo systemctl start sshd<enter><wait>"
  ]

  boot           = "c"
  boot_wait      = "<< nixos.boot_wait | default('10s') >>"
  communicator   = "ssh"
  http_directory = "http"
  http_interface = var.http_interface

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< nixos.ssh_timeout | default('45m') >>"
  ssh_pty                = true
  ssh_handshake_attempts = 15
}

build {
  name = "<< nixos.source_name >>"
  sources = ["source.proxmox-iso.<< nixos.source_name >>"]

  provisioner "shell" {
    inline = [
      "set -eux",
      "sudo parted /dev/vda -- mklabel msdos",
      "sudo parted /dev/vda -- mkpart primary ext4 1MiB 100%",
      "sudo mkfs.ext4 -F /dev/vda1",
      "sudo mount /dev/vda1 /mnt",
      "sudo nixos-generate-config --root /mnt"
    ]
  }

  provisioner "file" {
    source      = "files/configuration.nix"
    destination = "/tmp/configuration.nix"
  }

  provisioner "shell" {
    inline = [
      "set -eux",
      "sudo cp /tmp/configuration.nix /mnt/etc/nixos/configuration.nix",
      "sudo nixos-install --no-root-passwd",
      "sudo rm -f /mnt/etc/ssh/ssh_host_* || true",
      "sudo sync"
    ]
  }
}
