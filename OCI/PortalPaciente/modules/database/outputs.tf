output "db_system_id" {
  description = "OCID of the DB system."
  value       = oci_psql_db_system.this.id
}

output "admin_username" {
  description = "Admin user name."
  value       = oci_psql_db_system.this.admin_username
}
