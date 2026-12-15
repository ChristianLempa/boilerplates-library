source "proxmox-iso" "<< opensuse_microos_packer_source_name | default('pkr-opensuse-microos') >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  node                 = "<< proxmox_node >>"
  vm_name              = "<< opensuse_microos_vm_name | default('pkr-opensuse-microos') >>"
  template_description = "<< opensuse_microos_template_description | default('openSUSE MicroOS template') >>"

  iso_file         = "<< opensuse_microos_iso_file | default('local:iso/openSUSE-MicroOS-DVD-x86_64.iso') >>"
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
    "<enter><wait30>",
    "<enter><wait>"
  ]

  boot           = "c"
  boot_wait      = "<< opensuse_microos_boot_wait | default('10s') >>"
  communicator   = "ssh"
  http_directory = "http"
  http_interface = var.http_interface

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< opensuse_microos_ssh_timeout | default('35m') >>"
  ssh_pty                = true
  ssh_handshake_attempts = 15
}

build {
  name = "<< opensuse_microos_packer_source_name >>"
  sources = ["source.proxmox-iso.<< opensuse_microos_packer_source_name >>"]

  provisioner "shell" {
    inline = [
      "sudo transactional-update cleanup || true",
      "sudo cloud-init clean || true",
      "sudo rm -f /etc/ssh/ssh_host_*",
      "sudo truncate -s 0 /etc/machine-id",
      "sudo sync"
    ]
  }
}
