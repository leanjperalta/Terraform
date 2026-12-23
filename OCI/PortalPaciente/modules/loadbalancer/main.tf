locals {
  # OCI rule set names allow letters, numbers and underscores only.
  redirect_rule_set_name = "rs_http_to_https"
}

resource "oci_load_balancer_load_balancer" "this" {
  compartment_id             = var.compartment_id
  display_name               = var.display_name
  shape                      = "flexible"
  subnet_ids                 = [var.subnet_id]
  is_private                 = var.is_private
  network_security_group_ids = var.network_security_group_ids

  shape_details {
    minimum_bandwidth_in_mbps = var.min_bandwidth_mbps
    maximum_bandwidth_in_mbps = var.max_bandwidth_mbps
  }

  is_delete_protection_enabled = var.is_delete_protection_enabled

  # Request ID: the LB adds a unique ID header to each request it forwards
  # and to the matching response, so a request can be traced end to end.
  is_request_id_enabled = var.request_id_header != null
  request_id_header     = var.request_id_header

  freeform_tags = var.freeform_tags
}

resource "oci_load_balancer_backend_set" "this" {
  load_balancer_id = oci_load_balancer_load_balancer.this.id
  name             = var.backend_set_name
  policy           = var.backend_set_policy

  health_checker {
    protocol    = var.health_checker.protocol
    port        = var.health_checker.port
    url_path    = var.health_checker.protocol == "HTTP" ? var.health_checker.url_path : null
    return_code = var.health_checker.protocol == "HTTP" ? var.health_checker.return_code : null
  }
}

resource "oci_load_balancer_backend" "this" {
  for_each = { for b in var.backends : "${b.ip_address}:${b.port}" => b }

  load_balancer_id = oci_load_balancer_load_balancer.this.id
  backendset_name  = oci_load_balancer_backend_set.this.name
  ip_address       = each.value.ip_address
  port             = each.value.port
  weight           = each.value.weight
}

resource "oci_load_balancer_rule_set" "http_to_https" {
  count = var.http_redirect_to_https ? 1 : 0

  load_balancer_id = oci_load_balancer_load_balancer.this.id
  name             = local.redirect_rule_set_name

  items {
    action        = "REDIRECT"
    response_code = 301

    conditions {
      attribute_name  = "PATH"
      attribute_value = "/"
      operator        = "FORCE_LONGEST_PREFIX_MATCH"
    }

    redirect_uri {
      protocol = "HTTPS"
      host     = "{host}"
      port     = 443
      path     = "{path}"
      query    = "{query}"
    }
  }
}

resource "oci_load_balancer_listener" "https" {
  load_balancer_id         = oci_load_balancer_load_balancer.this.id
  name                     = var.https_listener_name
  default_backend_set_name = oci_load_balancer_backend_set.this.name
  port                     = 443
  protocol                 = "HTTP"

  ssl_configuration {
    certificate_ids         = var.certificate_ids
    cipher_suite_name       = var.ssl_cipher_suite_name
    protocols               = var.ssl_protocols
    server_order_preference = "ENABLED"
    verify_peer_certificate = false
  }
}

resource "oci_load_balancer_listener" "http" {
  load_balancer_id         = oci_load_balancer_load_balancer.this.id
  name                     = var.http_listener_name
  default_backend_set_name = oci_load_balancer_backend_set.this.name
  port                     = 80
  protocol                 = "HTTP"
  rule_set_names           = var.http_redirect_to_https ? [oci_load_balancer_rule_set.http_to_https[0].name] : []
}
