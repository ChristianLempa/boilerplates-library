resource "netbird_network" "network" {
  name = "<< tf_network_network_name >>"
<%- if network_description %>
  description = "<< network_description >>"
<%- endif %>
}
