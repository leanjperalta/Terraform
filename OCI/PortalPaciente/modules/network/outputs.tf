output "vcn_ids" {
  description = "Map of VCN display_name => OCID."
  value       = { for name, vcn in oci_core_vcn.this : name => vcn.id }
}

output "vcn_dns_labels" {
  description = "Map of VCN display_name => computed dns_label."
  value       = local.dns_labels
}

output "subnet_ids" {
  description = "Map of subnet display_name => OCID."
  value       = { for name, s in oci_core_subnet.this : name => s.id }
}

output "internet_gateway_ids" {
  description = "Map of internet gateway display_name => OCID."
  value       = { for name, g in oci_core_internet_gateway.this : name => g.id }
}

output "nat_gateway_ids" {
  description = "Map of NAT gateway display_name => OCID."
  value       = { for name, g in oci_core_nat_gateway.this : name => g.id }
}

output "route_table_ids" {
  description = "Map of route table display_name => OCID."
  value       = { for name, rt in oci_core_route_table.this : name => rt.id }
}

output "drg_attachment_ids" {
  description = "Map of DRG attachment display_name => OCID."
  value       = { for name, a in oci_core_drg_attachment.this : name => a.id }
}

output "security_list_ids" {
  description = "Map of security list display_name => OCID."
  value       = { for name, sl in oci_core_security_list.this : name => sl.id }
}

output "service_gateway_ids" {
  description = "Map of service gateway display_name => OCID."
  value       = { for name, g in oci_core_service_gateway.this : name => g.id }
}
