# OCI Cache (Redis). Endpoints are private IPs in var.subnet_id only; the
# service encrypts data at rest and requires TLS in transit.
resource "oci_redis_redis_cluster" "this" {
  compartment_id     = var.compartment_id
  display_name       = var.display_name
  software_version   = var.software_version
  cluster_mode       = var.cluster_mode
  node_count         = var.node_count
  node_memory_in_gbs = var.node_memory_in_gbs
  subnet_id          = var.subnet_id
  nsg_ids            = var.nsg_ids

  freeform_tags = var.freeform_tags
}
