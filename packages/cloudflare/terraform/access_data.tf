data "cloudflare_account" "main" {
  <## Account that owns the Access policies.
  @label Access account ID
  ##>
  account_id = "<< access.account_id >>"
}

data "cloudflare_zone" "main" {
  <## Zone that hosts the Access application.
  @label Access zone ID
  ##>
  zone_id = "<< access.zone_id >>"
}
