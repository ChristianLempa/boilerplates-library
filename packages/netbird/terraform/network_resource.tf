data "netbird_network" "parent_network" {
  <## Existing NetBird network used by the resource and the router.
  @example production-network
  ##>
  name = "<< network.parent_name >>"
}
<#-# Comma-separated existing NetBird groups to attach to the resource.
@example Administrators, DevOps
@multiline
##>
<% input network_resource.group_names | default("Administrators") %>
<%- for group_name in network_resource.group_names | split(',') %>
<%- if group_name | trim != "" %>

data "netbird_group" "group_<< group_name|trim|replace(' ', '_')|replace('-', '_') >>" {
  name = "<< group_name|trim >>"
}
<%- endif %>
<%- endfor %>

resource "netbird_network_resource" "<< resource_name if resource_name != "" else 'network_resource' >>" {
  network_id = data.netbird_network.parent_network.id
  name       = "<< network_resource.name >>"
  <%- if network_resource.description != "" %>
  <## Description shown on the network resource.
  @example Internal application endpoint
  @multiline
  ##>
  description = << network_resource.description | default("") | tojson >>
  <%- endif %>
  <## Host address, subnet or domain exposed by this resource.
  @example 10.20.0.0/24
  ##>
  address    = "<< network_resource.address >>"
  groups     = [
<%- for group_name in network_resource.group_names | split(',') %>
<%- if group_name | trim != "" %>
    data.netbird_group.group_<< group_name|trim|replace(' ', '_')|replace('-', '_') >>.id,
<%- endif %>
<%- endfor %>
  ]
  enabled    = << bool(network_resource.enabled) | default(true) >>
}
