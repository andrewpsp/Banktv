variable "gcp_project_id" {
  type        = string
  description = "GCP project ID hosting bootstrap state, KMS, and WIF pools."
}
variable "gcp_region" {
  type        = string
  default     = "us-east4"
  description = "Primary GCP region for bootstrap buckets and keys."
}
variable "alicloud_region" {
  type        = string
  default     = "us-east-1"
  description = "Primary Alibaba Cloud region for OSS state, KMS, and RAM roles."
}
variable "org_slug" {
  type        = string
  default     = "entercloud"
  description = "Deterministic naming prefix for bootstrap resources."
}
variable "github_repository" {
  type        = string
  description = "GitHub org/repo (e.g. Entercloud/arcreel-infra) allowed for OIDC federation."
}
