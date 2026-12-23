output "instance_configuration_id" {
  description = "OCID of the instance configuration."
  value       = oci_core_instance_configuration.this.id
}

output "instance_pool_id" {
  description = "OCID of the instance pool."
  value       = oci_core_instance_pool.this.id
}

output "autoscaling_configuration_id" {
  description = "OCID of the autoscaling configuration."
  value       = oci_autoscaling_auto_scaling_configuration.this.id
}
