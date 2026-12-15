resource "proxmox_vm_qemu" "<< resource_name if resource_name != '' else 'vmqemu' >>" {
  <## Name of the cloned virtual machine in Proxmox.
  @label VM name
  @example example-vm
  ##>
  <% input tf_vm_qemu_vm_name %>
  name = "<< tf_vm_qemu_vm_name >>"
  <## Leave blank to let Proxmox assign a VM ID.
  @example 20001
  ##>
  <% input vm_id | default("") %>
<%- if vm_id != "" %>
  vmid = "<< vm_id >>"
<%- endif %>
  <## Notes displayed for the VM in Proxmox.
  @label VM description
  @example Application server
  @multiline
  ##>
  <% input tf_vm_qemu_description | default("") %>
<%- if tf_vm_qemu_description != "" %>
  description = << tf_vm_qemu_description | replace('${', '$${') | replace('%{', '%%{') | tojson >>
<%- endif %>
  <## Proxmox tags for the cloned VM.
  @example docker
  ##>
  <% input tags | default("") %>
<%- if tags != "" %>
  tags = "<< tags >>"
<%- endif %>
  agent         = 1
  agent_timeout = 90
  <## Proxmox node that will host the VM.
  @label VM target node
  @example pve
  ##>
  <% input tf_vm_qemu_target_node %>
  target_node   = "<< tf_vm_qemu_target_node >>"

  define_connection_info = false

  <## Create a full clone instead of a linked clone. ##>
  full_clone = << full_clone | default(true) | lower >>
  <## Name of an existing Proxmox VM template to clone.
  @example pkr-ubuntu-24.04
  ##>
  <% input clone_template %>
  clone      = "<< clone_template >>"

  <## Start the VM automatically with its node. ##>
  onboot           = << onboot | default(true) | lower >>
  <## Proxmox VM startup order and delay.
  @example order=1,up=10
  ##>
  <% input startup | default("") %>
<%- if startup != "" %>
  startup          = "<< startup >>"
<%- endif %>
  <## Allow the provider to reboot the VM after a configuration change. ##>
  automatic_reboot = << automatic_reboot | default(false) | lower >>

  <## Guest OS type for QEMU. ##>
  qemu_os = "<< qemu_os | default('other') >>"
  bios    = "<< bios: ['seabios', 'ovmf'] | default('seabios') >>"

  cpu {
    <## Virtual CPU cores per socket.
    @label VM CPU cores
    @unit cores
    ##>
    cores   = << tf_vm_qemu_cpu_cores: range(1, 32, 1) | default(2) >>
    <## Virtual CPU sockets exposed to the guest.
    @label VM CPU sockets
    @unit sockets
    ##>
    sockets = << tf_vm_qemu_cpu_sockets: range(1, 8, 1) | default(1) >>
    type    = "<< cpu_type | default('host') >>"
  }

  <## RAM allocated to the VM and its balloon target.
  @label VM memory
  @unit MB
  ##>
  memory  = << tf_vm_qemu_memory_mb: range(512, 262144, 512) | default(4096) >>
  balloon = << tf_vm_qemu_memory_mb >>

  network {
    id     = 0
    <## Proxmox bridge for the VM's first network adapter. ##>
    bridge = "<< tf_vm_qemu_bridge | default('vmbr1') >>"
    model  = "<< network_model | default('virtio') >>"
  }

  scsihw = "virtio-scsi-pci"

  disks {
    ide {
      ide0 {
        cloudinit {
          <## Storage pool for the VM's cloud-init disk. ##>
          storage = "<< cloudinit_storage | default('local-lvm') >>"
        }
      }
    }

    virtio {
      virtio0 {
        disk {
          <## Storage pool for the VM's main disk. ##>
          storage   = "<< disk_storage | default('local-lvm') >>"
          <## Capacity of the VM's main disk.
          @label VM disk size
          @unit GB
          ##>
          size      = "<< disk_size_gb: range(8, 4096, 1) | default(32) >>G"
          iothread  = << disk_iothread | default(true) | lower >>
          replicate = << disk_replicate | default(true) | lower >>
        }
      }
    }
  }

  <## Cloud-init network configuration for the VM's first NIC.
  @example ip=192.0.2.10/24,gw=192.0.2.1
  ##>
  ipconfig0 = "<< ipconfig0 | default('ip=dhcp') >>"
  <## DNS server passed to the guest through cloud-init.
  @label VM nameserver
  @example 192.0.2.1
  ##>
  <% input tf_vm_qemu_nameserver | default("") %>
<%- if tf_vm_qemu_nameserver != "" %>
  nameserver = "<< tf_vm_qemu_nameserver >>"
<%- endif %>
  <## Guest account configured by cloud-init. ##>
  ciuser = "<< ci_user | default('admin') >>"
  <## Public SSH keys for cloud-init, one per line. Never enter private keys.
  @label SSH public keys
  @multiline
  ##>
  <% input ssh_key | default("") %>
<%- if ssh_key != "" %>
  sshkeys = << ssh_key | replace('${', '$${') | replace('%{', '%%{') | tojson >>
<%- endif %>

}
