<## Local Terraform label for this independent zone lookup. Avoid main and zone when using the other lookup files.
@example my_cloudflare_zone
##>
data "cloudflare_zone" "<< zone_data_name >>" {
  <## Cloudflare ID of the zone to look up.
  @example 123456789
  ##>
  zone_id = "<< zone_data_id >>"
}
