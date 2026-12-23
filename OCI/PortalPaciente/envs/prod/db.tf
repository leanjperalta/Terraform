# PostgreSQL DB system for PortalPaciente prd: single node (standalone),
# private endpoint only in snet-prd-ppac-gru-db-01. Access is limited to
# the app subnet (and 172.23.0.0/24) by sl-prd-ppac-db-01 in envs/network.
module "psql_db" {
  source = "../../modules/database"

  compartment_id = var.db_compartment_id
  display_name   = "psql-prd-ppac-db"
  description    = "PortalPaciente prd PostgreSQL database."

  # The API takes only the major version; OCI picks and patches the 16.x minor.
  db_version     = "16"
  shape          = "PostgreSQL.VM.Standard.E5.Flex"
  ocpu_count     = 2
  memory_in_gbs  = 32
  instance_count = 1
  iops           = 75000

  subnet_id = var.db_subnet_id
  # Reader endpoint: a separate read-only endpoint IP for read traffic.
  is_reader_endpoint_enabled = true

  admin_username                = var.db_admin_username
  admin_password_secret_id      = var.db_admin_password_secret_id
  admin_password_secret_version = var.db_admin_password_secret_version

  backup_retention_days = 14

  freeform_tags = {
    environment         = "prd"
    project             = "portalpaciente"
    owner               = var.owner_tag
    data-classification = "phi"
  }
}
