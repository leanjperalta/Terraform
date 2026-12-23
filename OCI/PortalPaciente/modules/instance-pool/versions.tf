terraform {
  required_providers {
    oci = {
      source = "oracle/oci"
      # lifecycle_management (pre-termination) first ships in 7.25.0.
      version = ">= 7.25.0"
    }
  }
}
