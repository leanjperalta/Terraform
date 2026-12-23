output "app_instance_id" {
  description = "OCID of the app instance."
  value       = module.app_instance.instance_id
}

output "app_instance_private_ip" {
  description = "Private IP of the app instance."
  value       = module.app_instance.private_ip
}

output "db_system_id" {
  description = "OCID of psql-dev-ppac-db."
  value       = module.psql_db.db_system_id
}

output "redis_cluster_id" {
  description = "OCID of rdis-dev-ppac-db."
  value       = module.redis_cache.cluster_id
}

output "redis_primary_fqdn" {
  description = "Private FQDN of the rdis-dev-ppac-db primary endpoint."
  value       = module.redis_cache.primary_fqdn
}
