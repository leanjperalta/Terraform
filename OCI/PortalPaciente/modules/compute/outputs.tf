output "instance_id" {
  description = "OCID of the instance."
  value       = oci_core_instance.this.id
}

output "private_ip" {
  description = "Primary private IP of the instance."
  value       = oci_core_instance.this.private_ip
}
