<## Terraform address label, not a Proxmox object name. Leave blank for lxc on containers and vmqemu on VMs.
@label Terraform resource label
@example my_guest
##>
<% input resource_name | default("") %>
resource "proxmox_lxc" "<< resource_name if resource_name != '' else 'lxc' >>" {
  <## Hostname inside the LXC container.
  @label Container hostname
  @example example-ct
  ##>
  <% input hostname %>
  hostname     = "<< hostname >>"
  <## Notes displayed for the container in Proxmox.
  @label Container description
  @example Application container
  @multiline
  ##>
  <% input tf_lxc_description | default("") %>
<%- if tf_lxc_description != "" %>
  description  = << tf_lxc_description | replace('${', '$${') | replace('%{', '%%{') | tojson >>
<%- endif %>
  <## Proxmox node that will host the container.
  @label LXC target node
  @example pve
  ##>
  <% input tf_lxc_target_node %>
  target_node  = "<< tf_lxc_target_node >>"
  unprivileged = << unprivileged | default(false) | lower >>
  <## Proxmox storage reference for an existing container template.
  @label LXC OS template
  @example local:vztmpl/example.tar.zst
  ##>
  <% input ostemplate %>
  ostemplate   = "<< ostemplate >>"

  <## CPU cores available to the container.
  @label LXC CPU cores
  ##>
  cores  = << cores: range(1, 32, 1) | default(4) >>
  <## Set to zero to disable swap for the container.
  @label LXC swap
  @unit MB
  ##>
  swap   = << swap_mb: range(0, 65536, 128) | default(512) >>
  <## RAM allocated to the container.
  @label LXC memory
  @unit MB
  ##>
  memory = << tf_lxc_memory_mb: range(256, 262144, 256) | default(8192) >>

  <## Start the container after creation. ##>
  start = << start_container | default(true) | lower >>

  rootfs {
    <## Storage pool for the container's root filesystem. ##>
    storage = "<< rootfs_storage | default('local-lvm') >>"
    <## Capacity of the container's root filesystem.
    @label LXC root disk size
    @unit GB
    ##>
    size    = "<< rootfs_size_gb: range(4, 4096, 1) | default(256) >>G"
  }

  <## DNS server used by the container.
  @label LXC nameserver
  @example 192.0.2.1
  ##>
  <% input tf_lxc_nameserver %>
  nameserver = "<< tf_lxc_nameserver >>"
  <## Search domain used by the container.
  @example home.arpa
  ##>
  <% input searchdomain | default("") %>
<%- if searchdomain != "" %>
  searchdomain = "<< searchdomain >>"
<%- endif %>

  network {
    <## Interface name inside the container. ##>
    name   = "<< network_name | default('eth0') >>"
    <## Proxmox bridge for the container. ##>
    bridge = "<< tf_lxc_bridge | default('vmbr1') >>"
    <## Container address with a CIDR prefix, or dhcp.
    @label LXC IP address
    @example 192.0.2.10/24
    ##>
    <% input ip_address %>
    ip     = "<< ip_address >>"
  }

  lifecycle {
    ignore_changes = [
      rootfs,
      network,
      cmode
    ]
  }
}
