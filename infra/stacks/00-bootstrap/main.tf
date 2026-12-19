provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}
provider "alicloud" {
  region = var.alicloud_region
}
# --- GCP: Remote Terraform State, Audit Logs & WIF Pool ---
resource "google_storage_bucket" "tf_state" {
  name                        = "${var.org_slug}-tfstate-${var.gcp_project_id}"
  location                    = var.gcp_region
  uniform_bucket_level_access = true
  force_destroy               = false
  versioning {
    enabled = true
  }
}

# --- GCP: CI Service Account & WIF Impersonation ---

resource "google_service_account" "gh_tf_runner" {
  account_id   = "${var.org_slug}-gh-tf"
  display_name = "GitHub Actions Terraform Runner"
}

resource "google_service_account_iam_member" "gh_tf_wif_binding" {
  service_account_id = google_service_account.gh_tf_runner.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github_pool.name}/attribute.repository/${var.github_repository}"
}

# --- Alibaba Cloud: RAM Role Trusted by GitHub OIDC Provider ---

resource "alicloud_ram_role" "gh_tf_runner" {
  role_name = "${var.org_slug}-gh-tf"
  assume_role_policy_document = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Federated = [alicloud_ims_oidc_provider.github_oidc.arn]
      }
      Condition = {
        StringEquals = {
          "oidc:iss" = "https://token.actions.githubusercontent.com"
          "oidc:aud" = "sts.aliyuncs.com"
        }
        StringLike = {
          "oidc:sub" = "repo:${var.github_repository}:*"
        }
      }
    }]
    Version = "1"
  })
}


resource "google_iam_workload_identity_pool" "github_pool" {
  workload_identity_pool_id = "${var.org_slug}-github-pool"
  display_name              = "GitHub Actions OIDC Pool"
  description               = "Federated identity root for CI/CD Terraform plans and applies."
}
resource "google_iam_workload_identity_pool_provider" "github_oidc" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github_pool.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-actions"
  display_name                       = "GitHub Actions OIDC"
  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }
  attribute_condition = "assertion.repository == '${var.github_repository}'"
}
# --- Alibaba Cloud: OSS State Bucket & IMS OIDC Provider ---
resource "alicloud_oss_bucket" "tf_state" {
  bucket = "${var.org_slug}-tfstate-${var.alicloud_region}"

  lifecycle {
    ignore_changes = [
      acl,
      versioning,
      server_side_encryption_rule,
    ]
  }
}

resource "alicloud_oss_bucket_acl" "tf_state" {
  bucket = alicloud_oss_bucket.tf_state.bucket
  acl    = "private"
}

resource "alicloud_oss_bucket_versioning" "tf_state" {
  bucket = alicloud_oss_bucket.tf_state.bucket
  status = "Enabled"
}

resource "alicloud_oss_bucket_server_side_encryption" "tf_state" {
  bucket        = alicloud_oss_bucket.tf_state.bucket
  sse_algorithm = "AES256"
}

resource "alicloud_ims_oidc_provider" "github_oidc" {
  oidc_provider_name = "${var.org_slug}-github-oidc"
  issuer_url         = "https://token.actions.githubusercontent.com"
  client_ids         = ["sts.aliyuncs.com"]
  fingerprints       = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
  description        = "OIDC trust root for CI/CD workers assuming Alibaba RAM roles."
}
