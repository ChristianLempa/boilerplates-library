data "netbird_network" "router_network" {
  name = "<< network.parent_name >>"
}
<#-# Route traffic through a single peer or a group of peers. ##>
<% input router.target_mode: ["peer_groups", "peer"] | default("peer_groups") %>
<%- if router.target_mode == "peer" %>

data "netbird_peer" "router_peer" {
  <## Existing peer to use as the router.
  @example gateway-peer
  ##>
  name = "<< router.peer_name >>"
}
<%- endif %>
<%- if router.target_mode == "peer_groups" %>

locals {
  router_peer_group_names = [
    <## Comma-separated existing NetBird groups that provide router peers.
    @example Routers,Gateways
    @multiline
    ##>
    for name in split(",", << router.peer_group_names | tojson >>) : trimspace(name)
    if trimspace(name) != ""
  ]
}

data "netbird_group" "router_peer_groups" {
  for_each = toset(local.router_peer_group_names)
  name     = each.value
}
<%- endif %>

resource "netbird_network_router" "<< resource_name if resource_name != "" else 'network_router' >>" {
  network_id  = data.netbird_network.router_network.id
  enabled     = << bool(router.enabled) | default(true) >>
  <## Masquerade routed traffic on the selected peer. ##>
  masquerade  = << bool(router.masquerade) | default(true) >>
  <## Lower metrics give a router higher priority. ##>
  metric      = << int(router.metric) | default(9999) >>
<%- if router.target_mode == "peer" %>
  peer        = data.netbird_peer.router_peer.id
<%- endif %>
<%- if router.target_mode == "peer_groups" %>
  peer_groups = [for name in local.router_peer_group_names : data.netbird_group.router_peer_groups[name].id]
<%- endif %>
}
