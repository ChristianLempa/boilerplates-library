data "cloudflare_account" "main" {
  <## Account that owns the Access policies.
  @label Access account ID
  ##>
  account_id = "<< tf_ztna_application_account_id_value >>"
}

data "cloudflare_zone" "main" {
  <## Zone that hosts the Access application.
  @label Access zone ID
  ##>
  zone_id = "<< zone_id_value >>"
}
