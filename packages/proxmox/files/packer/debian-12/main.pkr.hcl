source "proxmox-iso" "<< debian_12_packer_source_name >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  node                 = "<< proxmox_node >>"
  vm_name              = "<< debian_12_vm_name >>"
  template_description = "<< debian_12_template_description >>"

  iso_file         = "<< debian_12_iso_file >>"
  iso_storage_pool = "<< iso_storage_pool >>"
  unmount_iso      = true
  qemu_agent       = true

  scsi_controller = "virtio-scsi-pci"

  cores   = "<< debian_12_cpu_cores >>"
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
  boot_wait      = "<< debian_12_boot_wait >>"
  communicator   = "ssh"
  http_content = {
    "preseed.cfg" = templatefile("${path.root}/http/preseed.cfg.pkrtpl", { ssh_password = var.ssh_password })
  }
  http_interface = var.http_interface

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< debian_12_ssh_timeout >>"
  ssh_pty                = true
  ssh_handshake_attempts = 15
}

build {
  name = "<< debian_12_packer_source_name >>"
  sources = ["source.proxmox-iso.<< debian_12_packer_source_name >>"]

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
