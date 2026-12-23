terraform {
  required_providers {
    oci = {
      source = "oracle/oci"
      # is_request_id_enabled / request_id_header first ship in 6.9.0.
      version = ">= 6.9.0"
    }
  }
}
