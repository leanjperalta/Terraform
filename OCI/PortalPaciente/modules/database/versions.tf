terraform {
  required_providers {
    oci = {
      source = "oracle/oci"
      # network_details.is_reader_endpoint_enabled is missing in 5.x.
      version = ">= 7.25.0"
    }
  }
}
