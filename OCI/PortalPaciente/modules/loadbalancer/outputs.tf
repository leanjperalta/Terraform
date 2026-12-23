output "load_balancer_id" {
  description = "OCID of the load balancer."
  value       = oci_load_balancer_load_balancer.this.id
}

output "ip_addresses" {
  description = "IP addresses assigned to the load balancer."
  value       = [for ip in oci_load_balancer_load_balancer.this.ip_address_details : ip.ip_address]
}

output "backend_set_name" {
  description = "Name of the backend set."
  value       = oci_load_balancer_backend_set.this.name
}
