resource "dns_a_record_set" "dns_record" {
  <## Absolute DNS zone name including the trailing dot.
  @example home.arpa.
  ##>
  zone = "<< dns.zone >>"
  <## Hostname relative to the zone.
  @example www
  ##>
  name = "<< dns.name >>"
  addresses = [
    <## IPv4 address without a subnet mask.
    @example 192.0.2.10
    ##>
    "<< dns.ipv4_address >>"
  ]
  <## Time to live for the DNS record.
  @unit seconds
  ##>
  ttl = << int(dns.ttl) | min(60) | max(86400) | step(60) | default(3600) >>
}
