output "vcn_ids" {
  description = "Map of VCN display_name => OCID."
  value       = module.network.vcn_ids
}

output "subnet_ids" {
  description = "Map of subnet display_name => OCID."
  value       = module.network.subnet_ids
}

output "drg_attachment_ids" {
  description = "Map of DRG attachment display_name => OCID."
  value       = module.network.drg_attachment_ids
}

output "security_list_ids" {
  description = "Map of security list display_name => OCID."
  value       = module.network.security_list_ids
}

output "load_balancer_ids" {
  description = "Map of load balancer display_name => OCID."
  value = {
    "lb-prd-ppac-app" = module.lb_prd_ppac_app.load_balancer_id
    "lb-dev-ppac-app" = module.lb_dev_ppac_app.load_balancer_id
  }
}

output "load_balancer_ip_addresses" {
  description = "Map of load balancer display_name => assigned IP addresses."
  value = {
    "lb-prd-ppac-app" = module.lb_prd_ppac_app.ip_addresses
    "lb-dev-ppac-app" = module.lb_dev_ppac_app.ip_addresses
  }
}
