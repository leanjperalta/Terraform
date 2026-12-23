# PostgreSQL DB system for PortalPaciente dev: single node (standalone),
# private endpoint only in snet-dev-ppac-gru-db-01. Access is limited to
# the app subnet (and 172.23.0.0/24) by sl-dev-ppac-db-01 in envs/network.
module "psql_db" {
  source = "../../modules/database"

  compartment_id = var.db_compartment_id
  display_name   = "psql-dev-ppac-db"
  description    = "PortalPaciente dev PostgreSQL database."

  # The API takes only the major version; OCI picks and patches the 16.x minor.
  db_version     = "16"
  shape          = "PostgreSQL.VM.Standard.E5.Flex"
  ocpu_count     = 1
  memory_in_gbs  = 16
  instance_count = 1
  iops           = 75000

  subnet_id = var.db_subnet_id
  # No reader endpoint in dev.
  is_reader_endpoint_enabled = false

  admin_username                = var.db_admin_username
  admin_password_secret_id      = var.db_admin_password_secret_id
  admin_password_secret_version = var.db_admin_password_secret_version

  backup_retention_days = 7

  freeform_tags = {
    environment         = "dev"
    project             = "portalpaciente"
    owner               = var.owner_tag
    data-classification = "phi"
  }
}
