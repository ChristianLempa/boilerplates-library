<## @network
@label Networking
##>
resource "netbird_network" "<< resource_name if resource_name != "" else 'network' >>" {
  <## Name of the network to create, not an existing network lookup.
  @label Network name
  @example Homelab
  ##>
  name = "<< network.name >>"
<%- if network.description != "" %>
  <## Optional description for the new network.
  @example Internal services network
  @multiline
  ##>
  description = << network.description | default("") | tojson >>
<%- endif %>
}
