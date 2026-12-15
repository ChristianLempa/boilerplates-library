resource "proxmox_vm_qemu" "<< resource_name if resource_name != '' else 'vmqemu' >>" {
  <## Name of the cloned virtual machine in Proxmox.
  @label VM name
  @example example-vm
  ##>
  <% input vm.name %>
  name = "<< vm.name >>"
  <## Leave blank to let Proxmox assign a VM ID.
  @example 20001
  ##>
  <% input vm.id | default("") %>
<%- if vm.id != "" %>
  vmid = "<< vm.id >>"
<%- endif %>
  <## Notes displayed for the VM in Proxmox.
  @label VM description
  @example Application server
  @multiline
  ##>
  <% input vm.description | default("") %>
<%- if vm.description != "" %>
  description = << vm.description | replace('${', '$${') | replace('%{', '%%{') | tojson >>
<%- endif %>
  <## Proxmox tags for the cloned VM.
  @example docker
  ##>
  <% input vm.tags | default("") %>
<%- if vm.tags != "" %>
  tags = "<< vm.tags >>"
<%- endif %>
  agent         = 1
  agent_timeout = 90
  <## Proxmox node that will host the VM.
  @label VM target node
  @example pve
  ##>
  <% input vm.target_node %>
  target_node   = "<< vm.target_node >>"

  define_connection_info = false

  <## Create a full clone instead of a linked clone. ##>
  full_clone = << vm.full_clone | default(true) | lower >>
  <## Name of an existing Proxmox VM template to clone.
  @example pkr-ubuntu-24.04
  ##>
  <% input vm.clone_template %>
  clone      = "<< vm.clone_template >>"

  <## Start the VM automatically with its node. ##>
  onboot           = << vm.onboot | default(true) | lower >>
  <## Proxmox VM startup order and delay.
  @example order=1,up=10
  ##>
  <% input vm.startup | default("") %>
<%- if vm.startup != "" %>
  startup          = "<< vm.startup >>"
<%- endif %>
  <## Allow the provider to reboot the VM after a configuration change. ##>
  automatic_reboot = << vm.automatic_reboot | default(false) | lower >>

  <## Guest OS type for QEMU. ##>
  qemu_os = "<< vm.os | default('other') >>"
  bios    = "<< vm.bios: ['seabios', 'ovmf'] | default('seabios') >>"

  cpu {
    <## Virtual CPU cores per socket.
    @label VM CPU cores
    @unit cores
    ##>
    cores   = << resources.vm_cpu_cores: range(1, 32, 1) | default(2) >>
    <## Virtual CPU sockets exposed to the guest.
    @label VM CPU sockets
    @unit sockets
    ##>
    sockets = << resources.vm_cpu_sockets: range(1, 8, 1) | default(1) >>
    type    = "<< resources.vm_cpu_type | default('host') >>"
  }

  <## RAM allocated to the VM and its balloon target.
  @label VM memory
  @unit MB
  ##>
  memory  = << resources.vm_memory_mb: range(512, 262144, 512) | default(4096) >>
  balloon = << resources.vm_memory_mb >>

  network {
    id     = 0
    <## Proxmox bridge for the VM's first network adapter. ##>
    bridge = "<< network.vm_bridge | default('vmbr1') >>"
    model  = "<< network.vm_model | default('virtio') >>"
  }

  scsihw = "virtio-scsi-pci"

  disks {
    ide {
      ide0 {
        cloudinit {
          <## Storage pool for the VM's cloud-init disk. ##>
          storage = "<< storage.vm_cloud_init_pool | default('local-lvm') >>"
        }
      }
    }

    virtio {
      virtio0 {
        disk {
          <## Storage pool for the VM's main disk. ##>
          storage   = "<< storage.vm_disk_pool | default('local-lvm') >>"
          <## Capacity of the VM's main disk.
          @label VM disk size
          @unit GB
          ##>
          size      = "<< storage.vm_disk_size_gb: range(8, 4096, 1) | default(32) >>G"
          iothread  = << storage.vm_disk_iothread | default(true) | lower >>
          replicate = << storage.vm_disk_replicate | default(true) | lower >>
        }
      }
    }
  }

  <## Cloud-init network configuration for the VM's first NIC.
  @example ip=192.0.2.10/24,gw=192.0.2.1
  ##>
  ipconfig0 = "<< network.vm_ipconfig0 | default('ip=dhcp') >>"
  <## DNS server passed to the guest through cloud-init.
  @label VM nameserver
  @example 192.0.2.1
  ##>
  <% input network.vm_nameserver | default("") %>
<%- if network.vm_nameserver != "" %>
  nameserver = "<< network.vm_nameserver >>"
<%- endif %>
  <## Guest account configured by cloud-init. ##>
  ciuser = "<< cloud_init.user | default('admin') >>"
  <## Public SSH keys for cloud-init, one per line. Never enter private keys.
  @label SSH public keys
  @multiline
  ##>
  <% input cloud_init.ssh_key | default("") %>
<%- if cloud_init.ssh_key != "" %>
  sshkeys = << cloud_init.ssh_key | replace('${', '$${') | replace('%{', '%%{') | tojson >>
<%- endif %>

}
