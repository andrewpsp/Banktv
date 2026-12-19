terraform {
  backend "gcs" {
    prefix = "entercloud/arcreel/10-gcp-control-plane"
  }
}
