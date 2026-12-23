locals {
  # OCI dns_label: alphanumeric only, max 15 chars.
  dns_labels = {
    for name, cfg in var.vcns :
    name => substr(lower(replace(name, "/[^A-Za-z0-9]/", "")), 0, 15)
  }

  # Lets route_rules reference a gateway by a stable "<type>:<key>" string
  # instead of depending on resource addresses directly.
  network_entity_ids = merge(
    { for k, v in oci_core_internet_gateway.this : "internet_gateway:${k}" => v.id },
    { for k, v in oci_core_nat_gateway.this : "nat_gateway:${k}" => v.id },
    { for k, v in oci_core_service_gateway.this : "service_gateway:${k}" => v.id },
  )

  # "All <region> Services In Oracle Services Network" (OSN), used by the
  # service gateways and by route rules with destination = "osn".
  osn_service = one([
    for svc in data.oci_core_services.all.services : svc
    if length(regexall("All .* Services In Oracle Services Network", svc.name)) > 0
  ])

  # OCI security rules take IANA protocol numbers (or "all").
  protocol_numbers = {
    all  = "all"
    icmp = "1"
    tcp  = "6"
    udp  = "17"
  }
}

resource "oci_core_vcn" "this" {
  for_each = var.vcns

  compartment_id = var.compartment_id
  cidr_blocks    = [each.value.cidr_block]
  display_name   = each.key
  dns_label      = local.dns_labels[each.key]

  freeform_tags = merge(var.common_tags, {
    environment = each.value.environment
  })
}

resource "oci_core_internet_gateway" "this" {
  for_each = var.internet_gateways

  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this[each.value.vcn_key].id
  display_name   = each.key
  enabled        = true

  freeform_tags = merge(var.common_tags, {
    environment = each.value.environment
  })
}

resource "oci_core_nat_gateway" "this" {
  for_each = var.nat_gateways

  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this[each.value.vcn_key].id
  display_name   = each.key

  freeform_tags = merge(var.common_tags, {
    environment = each.value.environment
  })
}

data "oci_core_services" "all" {}

resource "oci_core_service_gateway" "this" {
  for_each = var.service_gateways

  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this[each.value.vcn_key].id
  display_name   = each.key

  services {
    service_id = local.osn_service.id
  }

  freeform_tags = merge(var.common_tags, {
    environment = each.value.environment
  })
}

resource "oci_core_route_table" "this" {
  for_each = var.route_tables

  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this[each.value.vcn_key].id
  display_name   = each.key

  dynamic "route_rules" {
    for_each = each.value.route_rules
    content {
      destination       = route_rules.value.destination == "osn" ? local.osn_service.cidr_block : route_rules.value.destination
      destination_type  = route_rules.value.destination == "osn" ? "SERVICE_CIDR_BLOCK" : "CIDR_BLOCK"
      network_entity_id = local.network_entity_ids["${route_rules.value.network_entity_type}:${route_rules.value.network_entity_key}"]
    }
  }

  freeform_tags = merge(var.common_tags, {
    environment = each.value.environment
  })
}

resource "oci_core_security_list" "this" {
  for_each = var.security_lists

  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this[each.value.vcn_key].id
  display_name   = each.key

  # All rules are stateful (stateless = false): return traffic for an
  # allowed connection is permitted automatically in the other direction.
  dynamic "ingress_security_rules" {
    for_each = each.value.ingress_rules
    content {
      protocol    = local.protocol_numbers[ingress_security_rules.value.protocol]
      source      = ingress_security_rules.value.cidr
      source_type = "CIDR_BLOCK"
      stateless   = false
      description = ingress_security_rules.value.description

      # Destination port only; source port range left unset = any source port.
      dynamic "tcp_options" {
        for_each = ingress_security_rules.value.protocol == "tcp" && ingress_security_rules.value.port != null ? [ingress_security_rules.value.port] : []
        content {
          min = tcp_options.value
          max = tcp_options.value
        }
      }

      dynamic "udp_options" {
        for_each = ingress_security_rules.value.protocol == "udp" && ingress_security_rules.value.port != null ? [ingress_security_rules.value.port] : []
        content {
          min = udp_options.value
          max = udp_options.value
        }
      }
    }
  }

  dynamic "egress_security_rules" {
    for_each = each.value.egress_rules
    content {
      protocol         = local.protocol_numbers[egress_security_rules.value.protocol]
      destination      = egress_security_rules.value.cidr
      destination_type = "CIDR_BLOCK"
      stateless        = false
      description      = egress_security_rules.value.description

      dynamic "tcp_options" {
        for_each = egress_security_rules.value.protocol == "tcp" && egress_security_rules.value.port != null ? [egress_security_rules.value.port] : []
        content {
          min = tcp_options.value
          max = tcp_options.value
        }
      }

      dynamic "udp_options" {
        for_each = egress_security_rules.value.protocol == "udp" && egress_security_rules.value.port != null ? [egress_security_rules.value.port] : []
        content {
          min = udp_options.value
          max = udp_options.value
        }
      }
    }
  }

  freeform_tags = merge(var.common_tags, {
    environment = each.value.environment
  })
}

resource "oci_core_subnet" "this" {
  for_each = var.subnets

  compartment_id             = var.compartment_id
  vcn_id                     = oci_core_vcn.this[each.value.vcn_key].id
  cidr_block                 = each.value.cidr_block
  display_name               = each.key
  dns_label                  = substr(lower(replace(each.key, "/[^A-Za-z0-9]/", "")), 0, 15)
  prohibit_public_ip_on_vnic = each.value.prohibit_public_ip

  route_table_id = (
    each.value.route_table_key != null
    ? oci_core_route_table.this[each.value.route_table_key].id
    : oci_core_vcn.this[each.value.vcn_key].default_route_table_id
  )

  # null => OCI attaches the VCN's default security list.
  security_list_ids = (
    each.value.security_list_keys != null
    ? [for k in each.value.security_list_keys : oci_core_security_list.this[k].id]
    : null
  )

  freeform_tags = merge(var.common_tags, {
    environment = each.value.environment
  })
}

resource "oci_core_drg_attachment" "this" {
  for_each = var.drg_attachments

  drg_id       = each.value.drg_id
  display_name = each.key

  network_details {
    id   = oci_core_vcn.this[each.value.vcn_key].id
    type = "VCN"
  }
}
