output "cluster_id" {
  description = "OCID of the cache cluster."
  value       = oci_redis_redis_cluster.this.id
}

output "primary_fqdn" {
  description = "Private FQDN of the primary endpoint."
  value       = oci_redis_redis_cluster.this.primary_fqdn
}
