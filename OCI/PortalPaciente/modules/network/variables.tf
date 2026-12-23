variable "compartment_id" {
  type        = string
  description = "OCID of the compartment the VCNs are created in."
}

variable "vcns" {
  type = map(object({
    cidr_block  = string
    environment = string
  }))
  description = "Map of VCN display_name => { cidr_block, environment }."
}

variable "common_tags" {
  type        = map(string)
  description = "Freeform tags applied to every resource, merged with a per-resource environment tag."
  default     = {}
}

variable "subnets" {
  type = map(object({
    vcn_key            = string
    cidr_block         = string
    environment        = string
    prohibit_public_ip = bool
    route_table_key    = optional(string)
    security_list_keys = optional(list(string))
  }))
  description = <<-EOT
    Map of subnet display_name => config. `vcn_key` must match a key in
    var.vcns. `route_table_key` must match a key in var.route_tables; leave
    null to use the VCN's default (ruleless) route table, i.e. a fully
    isolated subnet with no path outside the VCN. `security_list_keys` must
    match keys in var.security_lists; leave null to keep the VCN's default
    security list.
  EOT
  default     = {}
}

variable "internet_gateways" {
  type = map(object({
    vcn_key     = string
    environment = string
  }))
  description = "Map of internet gateway display_name => { vcn_key, environment }."
  default     = {}
}

variable "nat_gateways" {
  type = map(object({
    vcn_key     = string
    environment = string
  }))
  description = "Map of NAT gateway display_name => { vcn_key, environment }."
  default     = {}
}

variable "service_gateways" {
  type = map(object({
    vcn_key     = string
    environment = string
  }))
  description = "Map of service gateway display_name => { vcn_key, environment }. Always enabled for All <region> Services In Oracle Services Network."
  default     = {}
}

variable "route_tables" {
  type = map(object({
    vcn_key     = string
    environment = string
    route_rules = list(object({
      destination         = string # a CIDR, or "osn" for All <region> Services In Oracle Services Network
      network_entity_type = string # "internet_gateway", "nat_gateway" or "service_gateway"
      network_entity_key  = string # key into the matching gateway map
    }))
  }))
  description = "Map of route table display_name => { vcn_key, environment, route_rules }."
  default     = {}
}

variable "drg_attachments" {
  type = map(object({
    vcn_key     = string
    drg_id      = string
    environment = string
  }))
  description = <<-EOT
    Map of DRG attachment display_name => config. drg_id is the OCID of an
    externally managed DRG (not created by this module). OCI assigns the
    attachment's compartment automatically (inherited from the DRG), so it
    isn't configurable here.
  EOT
  default     = {}
}

variable "security_lists" {
  type = map(object({
    vcn_key     = string
    environment = string
    ingress_rules = optional(list(object({
      protocol    = string           # "tcp", "udp", "icmp" or "all"
      cidr        = string           # source CIDR
      port        = optional(number) # destination port (tcp/udp); null = all ports
      description = optional(string)
    })), [])
    egress_rules = optional(list(object({
      protocol    = string           # "tcp", "udp", "icmp" or "all"
      cidr        = string           # destination CIDR
      port        = optional(number) # destination port (tcp/udp); null = all ports
      description = optional(string)
    })), [])
  }))
  description = <<-EOT
    Map of security list display_name => config. All rules are stateful.
    Source ports are never restricted; `port` is the destination port.
    Anything not explicitly allowed is denied.
  EOT
  default     = {}

  validation {
    condition = alltrue(flatten([
      for sl in values(var.security_lists) : [
        for r in concat(sl.ingress_rules, sl.egress_rules) :
        contains(["tcp", "udp", "icmp", "all"], r.protocol)
      ]
    ]))
    error_message = "Security rule protocol must be one of: tcp, udp, icmp, all."
  }
}
