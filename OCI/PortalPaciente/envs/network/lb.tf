# Public application load balancers for PortalPaciente, one per environment.
# They live in cmp-shr-network on each VCN's lb subnet (public route table via
# the IGW). Ingress (80/443 from internet) and egress (80 to the app subnet)
# are governed by the sl-<env>-ppac-lb-01 security lists in main.tf.

module "lb_prd_ppac_app" {
  source = "../../modules/loadbalancer"

  compartment_id = var.shr_network_compartment_id
  display_name   = "lb-prd-ppac-app"
  subnet_id      = module.network.subnet_ids["snet-prd-ppac-gru-lb-01"]
  is_private     = false

  min_bandwidth_mbps = 10
  max_bandwidth_mbps = 10

  is_delete_protection_enabled = true

  request_id_header = "X-Request-Id"

  backend_set_name   = "bs_lb_2026-1201-1406"
  backend_set_policy = "ROUND_ROBIN" # weighted round robin
  backends           = var.lb_prd_backends

  https_listener_name   = "lis-lb-prd-ppac-app-https"
  http_listener_name    = "lis-lb-prd-ppac-app-http"
  certificate_ids       = var.lb_prd_certificate_ids
  ssl_cipher_suite_name = "oci-default-ssl-cipher-suite-v1"

  freeform_tags = {
    environment         = "prd"
    project             = "portalpaciente"
    owner               = var.owner_tag
    data-classification = "phi"
  }
}

module "lb_dev_ppac_app" {
  source = "../../modules/loadbalancer"

  compartment_id = var.shr_network_compartment_id
  display_name   = "lb-dev-ppac-app"
  subnet_id      = module.network.subnet_ids["snet-dev-ppac-gru-lb-01"]
  is_private     = false

  min_bandwidth_mbps = 10
  max_bandwidth_mbps = 10

  request_id_header = "X-Request-Id"

  backend_set_name   = "bs_lb_2026-1201-1406"
  backend_set_policy = "ROUND_ROBIN" # weighted round robin
  backends           = var.lb_dev_backends

  https_listener_name   = "lis-lb-dev-ppac-app-https"
  http_listener_name    = "lis-lb-dev-ppac-app-http"
  certificate_ids       = var.lb_dev_certificate_ids
  ssl_cipher_suite_name = "oci-default-ssl-cipher-suite-v1"

  freeform_tags = {
    environment         = "dev"
    project             = "portalpaciente"
    owner               = var.owner_tag
    data-classification = "phi"
  }
}
