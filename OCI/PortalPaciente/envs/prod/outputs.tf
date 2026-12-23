output "app_instance_id" {
  description = "OCID of the app instance."
  value       = module.app_instance.instance_id
}

output "app_instance_private_ip" {
  description = "Private IP of the app instance."
  value       = module.app_instance.private_ip
}

output "app_instance_configuration_id" {
  description = "OCID of icfg-prod-ppac-app."
  value       = module.app_pool.instance_configuration_id
}

output "app_instance_pool_id" {
  description = "OCID of ipool-prod-ppac-app."
  value       = module.app_pool.instance_pool_id
}

output "app_autoscaling_configuration_id" {
  description = "OCID of scal-prd-ppac-app."
  value       = module.app_pool.autoscaling_configuration_id
}

output "db_system_id" {
  description = "OCID of psql-prd-ppac-db."
  value       = module.psql_db.db_system_id
}

output "redis_cluster_id" {
  description = "OCID of rdis-prd-ppac-db."
  value       = module.redis_cache.cluster_id
}

output "redis_primary_fqdn" {
  description = "Private FQDN of the rdis-prd-ppac-db primary endpoint."
  value       = module.redis_cache.primary_fqdn
}
