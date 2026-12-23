terraform {
  required_version = ">= 1.6.0"

  required_providers {
    oci = {
      source = "oracle/oci"
      # >= 6.9.0 for load balancer Request ID (is_request_id_enabled).
      version = ">= 6.9.0, < 7.0.0"
    }
  }
}

provider "oci" {
  config_file_profile = var.oci_profile
  region              = var.region
}
