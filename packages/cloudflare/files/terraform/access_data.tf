data "cloudflare_account" "main" {
  account_id = "<< tf_ztna_application_account_id_value >>"
}

data "cloudflare_zone" "main" {
  zone_id = "<< zone_id_value >>"
}
