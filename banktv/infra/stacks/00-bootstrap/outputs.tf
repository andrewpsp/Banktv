output "gcp_state_bucket" {
  value = google_storage_bucket.tf_state.name
}
output "gcp_wif_provider_name" {
  value = google_iam_workload_identity_pool_provider.github_oidc.name
}
output "alicloud_state_bucket" {
  value = alicloud_oss_bucket.tf_state.bucket
}
output "alicloud_ram_oidc_provider_arn" {
  value = alicloud_ram_oidc_provider.github_oidc.arn
}
