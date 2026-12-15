resource "netbird_network" "<< resource_name if resource_name != "" else 'network' >>" {
  <## Name of the network to create, not an existing network lookup.
  @label Network name
  @example Homelab
  ##>
  name = "<< tf_network_network_name >>"
<%- if network_description != "" %>
  <## Optional description for the new network.
  @example Internal services network
  @multiline
  ##>
  description = << network_description | default("") | tojson >>
<%- endif %>
}
