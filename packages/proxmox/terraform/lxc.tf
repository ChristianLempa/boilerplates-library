<## @network
@label Networking
##>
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
  <% input lxc.hostname %>
  hostname     = "<< lxc.hostname >>"
  <## Notes displayed for the container in Proxmox.
  @label Container description
  @example Application container
  @multiline
  ##>
  <% input lxc.description | default("") %>
<%- if lxc.description != "" %>
  description  = << lxc.description | replace('${', '$${') | replace('%{', '%%{') | tojson >>
<%- endif %>
  <## Proxmox node that will host the container.
  @label LXC target node
  @example pve
  ##>
  <% input lxc.target_node %>
  target_node  = "<< lxc.target_node >>"
  unprivileged = << security.lxc_unprivileged | default(false) | lower >>
  <## Proxmox storage reference for an existing container template.
  @label LXC OS template
  @example local:vztmpl/example.tar.zst
  ##>
  <% input lxc.os_template %>
  ostemplate   = "<< lxc.os_template >>"

  <## CPU cores available to the container.
  @label LXC CPU cores
  ##>
  cores  = << resources.lxc_cpu_cores: range(1, 32, 1) | default(4) >>
  <## Set to zero to disable swap for the container.
  @label LXC swap
  @unit MB
  ##>
  swap   = << resources.lxc_swap_mb: range(0, 65536, 128) | default(512) >>
  <## RAM allocated to the container.
  @label LXC memory
  @unit MB
  ##>
  memory = << resources.lxc_memory_mb: range(256, 262144, 256) | default(8192) >>

  <## Start the container after creation. ##>
  start = << lxc.start | default(true) | lower >>

  rootfs {
    <## Storage pool for the container's root filesystem. ##>
    storage = "<< storage.lxc_rootfs_pool | default('local-lvm') >>"
    <## Capacity of the container's root filesystem.
    @label LXC root disk size
    @unit GB
    ##>
    size    = "<< storage.lxc_rootfs_size_gb: range(4, 4096, 1) | default(256) >>G"
  }

  <## DNS server used by the container.
  @label LXC nameserver
  @example 192.0.2.1
  ##>
  <% input network.lxc_nameserver %>
  nameserver = "<< network.lxc_nameserver >>"
  <## Search domain used by the container.
  @example home.arpa
  ##>
  <% input network.lxc_search_domain | default("") %>
<%- if network.lxc_search_domain != "" %>
  searchdomain = "<< network.lxc_search_domain >>"
<%- endif %>

  network {
    <## Interface name inside the container. ##>
    name   = "<< network.lxc_interface | default('eth0') >>"
    <## Proxmox bridge for the container. ##>
    bridge = "<< network.lxc_bridge | default('vmbr1') >>"
    <## Container address with a CIDR prefix, or dhcp.
    @label LXC IP address
    @example 192.0.2.10/24
    ##>
    <% input network.lxc_ip_address %>
    ip     = "<< network.lxc_ip_address >>"
  }

  lifecycle {
    ignore_changes = [
      rootfs,
      network,
      cmode
    ]
  }
}
