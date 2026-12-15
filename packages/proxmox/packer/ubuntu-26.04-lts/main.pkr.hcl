source "proxmox-iso" "<< ubuntu_26_04_lts.source_name | default('pkr-ubuntu-26-04') >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  node                 = "<< packer.node >>"
  vm_name              = "<< ubuntu_26_04_lts.vm_name | default('pkr-ubuntu-26.04') >>"
  template_description = "<< ubuntu_26_04_lts.template_description | default('Ubuntu 26.04 LTS') >>"

  iso_file         = "<< ubuntu_26_04_lts.iso_file | default('local:iso/ubuntu-26.04-live-server-amd64.iso') >>"
  iso_storage_pool = "<< storage.iso_pool >>"
  unmount_iso      = true
  qemu_agent       = true

  scsi_controller = "virtio-scsi-pci"

  cores   = "<< resources.packer_cpu_cores if resources.packer_cpu_cores != '' else '1' >>"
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
    "<esc><wait>",
    "e<wait>",
    "<down><down><down><end>",
    "<bs><bs><bs><bs><wait>",
    "autoinstall ds=nocloud-net\\;s=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ ---<wait>",
    "<f10><wait>"
  ]

  boot         = "c"
  boot_wait    = "<< ubuntu_26_04_lts.boot_wait | default('15s') >>"
  communicator = "ssh"

  http_content = {
    "user-data" = templatefile("${path.root}/http/user-data.pkrtpl", {
      ssh_username        = var.ssh_username
      admin_password_hash = var.admin_password_hash
    })
    "meta-data" = ""
  }
  http_interface = var.http_interface

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< ubuntu_26_04_lts.ssh_timeout | default('45m') >>"
  ssh_pty                = true
  ssh_handshake_attempts = 15
}

build {
  name = "<< ubuntu_26_04_lts.source_name >>"
  sources = [
    "source.proxmox-iso.<< ubuntu_26_04_lts.source_name >>"
  ]

  provisioner "shell" {
    inline = [
      "while [ ! -f /var/lib/cloud/instance/boot-finished ]; do echo 'Waiting for cloud-init...'; sleep 1; done",
      "sudo rm /etc/ssh/ssh_host_*",
      "sudo truncate -s 0 /etc/machine-id",
      "sudo sed -i 's/^GRUB_CMDLINE_LINUX=\\\"/GRUB_CMDLINE_LINUX=\\\"net.ifnames=0 biosdevname=0 /' /etc/default/grub",
      "sudo update-grub",
      "sudo apt -y autoremove --purge",
      "sudo apt -y clean",
      "sudo apt -y autoclean",
      "sudo cloud-init clean",
      "sudo rm -f /etc/cloud/cloud.cfg.d/subiquity-disable-cloudinit-networking.cfg",
      "sudo rm -f /etc/cloud/cloud.cfg.d/00-subiquity-disable-cloudinit-networking.cfg",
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
