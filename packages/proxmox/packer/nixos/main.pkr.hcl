source "proxmox-iso" "<< nixos_packer_source_name | default('pkr-nixos') >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  node                 = "<< proxmox_node >>"
  vm_name              = "<< nixos_vm_name | default('pkr-nixos') >>"
  template_description = "<< nixos_template_description | default('NixOS template') >>"

  iso_file         = "<< nixos_iso_file | default('local:iso/nixos-minimal-x86_64-linux.iso') >>"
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
    "sudo passwd nixos<enter><wait>",
    "${var.ssh_password}<enter><wait>",
    "${var.ssh_password}<enter><wait>",
    "sudo systemctl start sshd<enter><wait>"
  ]

  boot           = "c"
  boot_wait      = "<< nixos_boot_wait | default('10s') >>"
  communicator   = "ssh"
  http_directory = "http"
  http_interface = var.http_interface

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< nixos_ssh_timeout | default('45m') >>"
  ssh_pty                = true
  ssh_handshake_attempts = 15
}

build {
  name = "<< nixos_packer_source_name >>"
  sources = ["source.proxmox-iso.<< nixos_packer_source_name >>"]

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
