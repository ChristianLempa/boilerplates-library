resource "cloudflare_zero_trust_tunnel_cloudflared_config" "<< resource_name if resource_name != '' else 'tunnel_config' >>" {
  <## Account that owns the tunnel.
  @label Tunnel account ID
  ##>
  account_id = "<< tf_zero_trust_tunnel_config_account_id_value >>"
  <## ID of an existing remotely managed tunnel, not its connector token. ##>
  tunnel_id  = "<< tunnel_id >>"

  config = {
    ingress = [
      {
        <## Public hostname routed through the tunnel.
        @example app.home.arpa
        ##>
        hostname = "<< ingress_hostname >>"
        <## Origin URL reachable from the connector.
        @example https://app.internal
        ##>
        service  = "<< ingress_service >>"
      },
      {
        <## Catch-all service for requests that match no hostname. ##>
        service = "<< fallback_service | default("http_status:404") >>"
      }
    ]
  }

}
