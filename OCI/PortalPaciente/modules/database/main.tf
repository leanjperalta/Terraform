# OCI Database with PostgreSQL. Storage is encrypted at rest with an
# Oracle-managed key; endpoints are private IPs in var.subnet_id only (the
# service has no public endpoint option).
resource "oci_psql_db_system" "this" {
  compartment_id = var.compartment_id
  display_name   = var.display_name
  description    = var.description
  db_version     = var.db_version

  shape                       = var.shape
  instance_ocpu_count         = var.ocpu_count
  instance_memory_size_in_gbs = var.memory_in_gbs
  instance_count              = var.instance_count

  storage_details {
    system_type           = "OCI_OPTIMIZED_STORAGE"
    is_regionally_durable = true
    iops                  = var.iops
  }

  network_details {
    subnet_id                  = var.subnet_id
    nsg_ids                    = var.nsg_ids
    is_reader_endpoint_enabled = var.is_reader_endpoint_enabled
  }

  credentials {
    username = var.admin_username

    password_details {
      password_type  = "VAULT_SECRET"
      secret_id      = var.admin_password_secret_id
      secret_version = var.admin_password_secret_version
    }
  }

  management_policy {
    backup_policy {
      kind           = "DAILY"
      backup_start   = var.backup_start
      retention_days = var.backup_retention_days
    }
  }

  freeform_tags = var.freeform_tags
}
