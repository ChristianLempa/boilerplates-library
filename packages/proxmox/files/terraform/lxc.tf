resource "proxmox_lxc" "<< tf_lxc_resource_name >>" {
  hostname     = "<< hostname >>"
<%- if tf_lxc_description %>
  description  = "<< tf_lxc_description >>"
<%- endif %>
  target_node  = "<< tf_lxc_target_node >>"
  unprivileged = << unprivileged | lower >>
  ostemplate   = "<< ostemplate >>"

  cores  = << cores >>
  swap   = << swap_mb >>
  memory = << tf_lxc_memory_mb >>

  start = << start_container | lower >>

  rootfs {
    storage = "<< rootfs_storage >>"
    size    = "<< rootfs_size_gb >>G"
  }

  nameserver = "<< tf_lxc_nameserver >>"
<%- if searchdomain %>
  searchdomain = "<< searchdomain >>"
<%- endif %>

  network {
    name   = "<< network_name >>"
    bridge = "<< tf_lxc_bridge >>"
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
