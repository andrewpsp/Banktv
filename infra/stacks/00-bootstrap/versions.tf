terraform {
  required_version = ">= 1.9.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
    alicloud = {
      source  = "aliyun/alicloud"
      version = "2.5.0"
    }
  }
}
