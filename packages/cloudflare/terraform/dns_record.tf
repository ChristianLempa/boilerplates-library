data "cloudflare_zone" "zone" {
  <## Zone in which to create the DNS record.
  @label DNS zone ID
  @example 123456789
  ##>
  zone_id = "<< dns.zone_id >>"
}

resource "cloudflare_dns_record" "<< resource_name if resource_name != '' else 'dns_record' >>" {
  zone_id = data.cloudflare_zone.zone.zone_id
  <## Use @ for the root of the zone.
  @label Record name
  ##>
  name    = "<< dns.name | default("app") >>"
  type    = "<< dns.record_type: ["A", "AAAA", "CNAME", "TXT", "MX"] | default("A") >>"
<%- if dns.record_type == "A" %>
  <## IPv4 address for the A record.
  @example 192.0.2.1
  ##>
  content = "<< dns.ipv4_address >>"
<%- elif dns.record_type == "AAAA" %>
  <## IPv6 address for the AAAA record.
  @example 2001:db8::1
  ##>
  content = "<< dns.ipv6_address >>"
<%- elif dns.record_type == "CNAME" %>
  <## Canonical hostname to alias.
  @example origin.example.com
  ##>
  content = "<< dns.target_hostname >>"
<%- elif dns.record_type == "TXT" %>
  <## Enter the TXT record as plain text, without Terraform quoting.
  @label TXT value
  @example v=spf1 include:_spf.example.com ~all
  @multiline
  ##>
  content = << dns.text_value | replace('${', '$${') | replace('%{', '%%{') | tojson >>
<%- elif dns.record_type == "MX" %>
  <## Hostname of the mail exchanger.
  @example mail.example.com
  ##>
  content  = "<< dns.mail_server >>"
  <## Lower numbers give an MX record higher priority. ##>
  priority = << dns.priority | default(10) >>
<%- endif %>
<%- if dns.record_type in ["A", "AAAA", "CNAME"] %>
  <## Route requests through Cloudflare instead of publishing a DNS-only record. ##>
  proxied = << dns.proxied | default(true) | lower >>
<%- endif %>
  <## Set 1 for automatic TTL or enter 60–86400 seconds. Proxied records use automatic TTL.
  @label TTL
  @unit seconds
  ##>
  ttl     = << dns.ttl | default(1) >>
}
