source "proxmox-iso" "<< fedora_server.source_name | default('pkr-fedora-server') >>" {
  proxmox_url              = var.proxmox_api_url
  username                 = var.proxmox_api_token_id
  token                    = var.proxmox_api_token_secret
  insecure_skip_tls_verify = false

  node                 = "<< packer.node >>"
  vm_name              = "<< fedora_server.vm_name | default('pkr-fedora-server') >>"
  template_description = "<< fedora_server.template_description | default('Fedora Server template') >>"

  iso_file         = "<< fedora_server.iso_file | default('local:iso/Fedora-Server-dvd-x86_64.iso') >>"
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

  boot_command = ["<up><wait>", "e<wait>", "<down><down><end> inst.text inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ks.cfg<wait>", "<leftCtrlOn>x<leftCtrlOff>"]

  boot           = "c"
  boot_wait      = "<< fedora_server.boot_wait | default('10s') >>"
  communicator   = "ssh"
  http_content = {
    "ks.cfg" = templatefile("${path.root}/http/ks.cfg.pkrtpl", { ssh_password = var.ssh_password })
  }
  http_interface = var.http_interface

  ssh_username = var.ssh_username
  ssh_password = var.ssh_password

  ssh_timeout            = "<< fedora_server.ssh_timeout | default('35m') >>"
  ssh_pty                = true
  ssh_handshake_attempts = 15
}

build {
  name = "<< fedora_server.source_name >>"
  sources = ["source.proxmox-iso.<< fedora_server.source_name >>"]

  provisioner "shell" {
    inline = [
      "sudo dnf -y clean all",
      "sudo cloud-init clean || true",
      "sudo rm -f /etc/ssh/ssh_host_*",
      "sudo truncate -s 0 /etc/machine-id",
      "sudo sync"
    ]
  }
}
