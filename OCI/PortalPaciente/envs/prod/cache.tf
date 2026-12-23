# OCI Cache (Redis) for PortalPaciente prd: non-sharded, single node, in the
# same compartment and private DB subnet as psql-prd-ppac-db. Port 6379 is
# reachable only from the app subnet (and 172.23.0.0/24) via sl-prd-ppac-db-01.
module "redis_cache" {
  source = "../../modules/cache"

  compartment_id     = var.db_compartment_id
  display_name       = "rdis-prd-ppac-db"
  software_version   = "REDIS_7_0"
  cluster_mode       = "NONSHARDED"
  node_count         = 1
  node_memory_in_gbs = 4
  subnet_id          = var.db_subnet_id

  freeform_tags = {
    environment         = "prd"
    project             = "portalpaciente"
    owner               = var.owner_tag
    data-classification = "phi"
  }
}
