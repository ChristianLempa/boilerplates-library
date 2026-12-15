resource "cloudflare_zero_trust_tunnel_cloudflared_config" "<< resource_name if resource_name != '' else 'tunnel_config' >>" {
  <## Account that owns the tunnel.
  @label Tunnel account ID
  ##>
  account_id = "<< tunnel.account_id >>"
  <## ID of an existing remotely managed tunnel, not its connector token. ##>
  tunnel_id  = "<< tunnel.id >>"

  config = {
    ingress = [
      {
        <## Public hostname routed through the tunnel.
        @example app.home.arpa
        ##>
        hostname = "<< ingress.hostname >>"
        <## Origin URL reachable from the connector.
        @example https://app.internal
        ##>
        service  = "<< ingress.service >>"
      },
      {
        <## Catch-all service for requests that match no hostname. ##>
        service = "<< ingress.fallback_service | default("http_status:404") >>"
      }
    ]
  }

}
