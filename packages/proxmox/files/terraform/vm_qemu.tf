resource "proxmox_vm_qemu" "<< tf_vm_qemu_resource_name >>" {
  name = "<< tf_vm_qemu_vm_name >>"
<%- if vm_id %>
  vmid = "<< vm_id >>"
<%- endif %>
<%- if tf_vm_qemu_description %>
  description = "<< tf_vm_qemu_description >>"
<%- endif %>
<%- if tags %>
  tags = "<< tags >>"
<%- endif %>
  agent         = 1
  agent_timeout = 90
  target_node   = "<< tf_vm_qemu_target_node >>"

  define_connection_info = false

  full_clone = << full_clone | lower >>
  clone      = "<< clone_template >>"

  onboot           = << onboot | lower >>
<%- if startup %>
  startup          = "<< startup >>"
<%- endif %>
  automatic_reboot = << automatic_reboot | lower >>

  qemu_os = "<< qemu_os >>"
  bios    = "<< bios >>"

  cpu {
    cores   = << tf_vm_qemu_cpu_cores >>
    sockets = << tf_vm_qemu_cpu_sockets >>
    type    = "<< cpu_type >>"
  }

  memory  = << tf_vm_qemu_memory_mb >>
  balloon = << tf_vm_qemu_memory_mb >>

  network {
    id     = 0
    bridge = "<< tf_vm_qemu_bridge >>"
    model  = "<< network_model >>"
  }

  scsihw = "virtio-scsi-pci"

  disks {
    ide {
      ide0 {
        cloudinit {
          storage = "<< cloudinit_storage >>"
        }
      }
    }

    virtio {
      virtio0 {
        disk {
          storage   = "<< disk_storage >>"
          size      = "<< disk_size_gb >>G"
          iothread  = << disk_iothread | lower >>
          replicate = << disk_replicate | lower >>
        }
      }
    }
  }

  ipconfig0 = "<< ipconfig0 >>"
<%- if tf_vm_qemu_nameserver %>
  nameserver = "<< tf_vm_qemu_nameserver >>"
<%- endif %>
  ciuser = "<< ci_user >>"
<%- if ssh_key %>
  sshkeys = "<< ssh_key >>"
<%- endif %>

}
