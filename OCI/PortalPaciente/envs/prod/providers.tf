terraform {
  required_version = ">= 1.6.0"

  required_providers {
    oci = {
      source = "oracle/oci"
      # >= 7.25.0 for instance pool lifecycle_management (pre-termination).
      version = ">= 7.25.0, < 8.0.0"
    }
  }
}

provider "oci" {
  config_file_profile = var.oci_profile
  region              = var.region
}
