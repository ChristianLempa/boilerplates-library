resource "dns_a_record_set" "dns_record" {
  <## Absolute DNS zone name including the trailing dot.
  @example home.arpa.
  ##>
  zone = "<< dns_zone >>"
  <## Hostname relative to the zone.
  @example www
  ##>
  name = "<< dns_hostname >>"
  addresses = [
    <## IPv4 address without a subnet mask.
    @example 192.0.2.10
    ##>
    "<< ip_address >>"
  ]
  <## Time to live for the DNS record.
  @label TTL
  @unit seconds
  ##>
  ttl = << dns_ttl: range(60, 86400, 60) | default(3600) >>
}
