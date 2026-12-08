# BIND9

The most widely used authoritative and recursive DNS server. This template includes example zones, TSIG authentication for secure zone transfers, and DNSSEC support.

Outputs: [`deployment/`](deployment/), [`terraform/`](terraform/).

`terraform/a_record.tf` is an optional RFC 2136 update example for an existing writable zone. Configure the `hashicorp/dns` provider with the update endpoint and supply the matching TSIG key outside the package. Enable BIND's update permission for that key before using the example.
