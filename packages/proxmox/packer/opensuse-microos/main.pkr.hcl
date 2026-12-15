source "proxmox-iso" "<< opensuse_microos.source_name | default('pkr-opensuse-microos') >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  node                 = "<< packer.node >>"
  vm_name              = "<< opensuse_microos.vm_name | default('pkr-opensuse-microos') >>"
  template_description = "<< opensuse_microos.template_description | default('openSUSE MicroOS template') >>"

  iso_file         = "<< opensuse_microos.iso_file | default('local:iso/openSUSE-MicroOS-DVD-x86_64.iso') >>"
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
    "<enter><wait30>",
    "<enter><wait>"
  ]

  boot           = "c"
  boot_wait      = "<< opensuse_microos.boot_wait | default('10s') >>"
  communicator   = "ssh"
  http_directory = "http"
  http_interface = var.http_interface

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< opensuse_microos.ssh_timeout | default('35m') >>"
  ssh_pty                = true
  ssh_handshake_attempts = 15
}

build {
  name = "<< opensuse_microos.source_name >>"
  sources = ["source.proxmox-iso.<< opensuse_microos.source_name >>"]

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
