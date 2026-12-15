source "proxmox-iso" "<< ubuntu_24_04_lts_packer_source_name | default('pkr-ubuntu-24-04') >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  node                 = "<< proxmox_node >>"
  vm_name              = "<< ubuntu_24_04_lts_vm_name | default('pkr-ubuntu-24.04') >>"
  template_description = "<< ubuntu_24_04_lts_template_description | default('Ubuntu 24.04 LTS (Noble Numbat)') >>"

  iso_file         = "<< ubuntu_24_04_lts_iso_file | default('local:iso/ubuntu-24.04-live-server-amd64.iso') >>"
  iso_storage_pool = "<< iso_storage_pool >>"
  unmount_iso      = true
  qemu_agent       = true

  scsi_controller = "virtio-scsi-pci"

  cores   = "<< packer_cpu_cores if packer_cpu_cores != '' else '1' >>"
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
    "e<wait>",
    "<down><down><down><end>",
    "<bs><bs><bs><bs><wait>",
    "autoinstall ds=nocloud-net\\;s=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ ---<wait>",
    "<f10><wait>"
  ]

  boot         = "c"
  boot_wait    = "<< ubuntu_24_04_lts_boot_wait | default('6s') >>"
  communicator = "ssh"

  http_content = {
    "user-data" = templatefile("${path.root}/http/user-data.pkrtpl", {
      ssh_username        = var.ssh_username
      admin_password_hash = var.admin_password_hash
    })
    "meta-data" = ""
  }
<%- if packer_http_interface != "" %>
  http_interface = var.http_interface
<%- endif %>

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< ubuntu_24_04_lts_ssh_timeout | default('30m') >>"
  ssh_pty                = true
  ssh_handshake_attempts = 15
}

build {
  name = "<< ubuntu_24_04_lts_packer_source_name >>"
  sources = [
    "source.proxmox-iso.<< ubuntu_24_04_lts_packer_source_name >>"
  ]

  provisioner "shell" {
    inline = [
      "while [ ! -f /var/lib/cloud/instance/boot-finished ]; do echo 'Waiting for cloud-init...'; sleep 1; done",
      "sudo rm /etc/ssh/ssh_host_*",
      "sudo truncate -s 0 /etc/machine-id",
      "sudo apt -y autoremove --purge",
      "sudo apt -y clean",
      "sudo apt -y autoclean",
      "sudo cloud-init clean",
      "sudo rm -f /etc/cloud/cloud.cfg.d/subiquity-disable-cloudinit-networking.cfg",
      "sudo rm -f /etc/netplan/00-installer-config.yaml",
      "sudo sync"
    ]
  }

  provisioner "file" {
    source      = "files/99-pve.cfg"
    destination = "/tmp/99-pve.cfg"
  }

  provisioner "shell" {
    inline = ["sudo cp /tmp/99-pve.cfg /etc/cloud/cloud.cfg.d/99-pve.cfg"]
  }
}
