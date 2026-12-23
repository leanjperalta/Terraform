variable "tenancy_ocid" {
  type        = string
  description = "OCID of the tenancy."
}

variable "region" {
  type        = string
  description = "OCI region, e.g. sa-saopaulo-1."
}

variable "oci_profile" {
  type        = string
  description = "Profile name in ~/.oci/config."
  default     = "DEFAULT"
}

variable "shr_network_compartment_id" {
  type        = string
  description = "OCID of cmp-shr-network (tenancy root -> cmp-lz -> cmp-shr-network)."
}

variable "owner_tag" {
  type        = string
  description = "Value for the 'owner' freeform tag applied to resources in this root config."
  default     = "platform-team"
}

variable "drg_drp_id" {
  type        = string
  description = "OCID of the externally managed DRG-drp (lives in the drp compartment, a sibling of cmp-lz; not created by this root)."
}

variable "lb_prd_certificate_ids" {
  type        = list(string)
  description = "OCI Certificates service certificate OCID(s) for the HTTPS listener of lb-prd-ppac-app."
}

variable "lb_dev_certificate_ids" {
  type        = list(string)
  description = "OCI Certificates service certificate OCID(s) for the HTTPS listener of lb-dev-ppac-app."
}

variable "lb_prd_backends" {
  type = list(object({
    ip_address = string
    port       = number
    weight     = optional(number, 1)
  }))
  description = "Backends of bs_lb_2026-1201-1406 on lb-prd-ppac-app: private IPs in snet-prd-ppac-gru-app-01 (see envs/prod output app_instance_private_ip)."
  default     = []
}

variable "lb_dev_backends" {
  type = list(object({
    ip_address = string
    port       = number
    weight     = optional(number, 1)
  }))
  description = "Backends of bs_lb_2026-1201-1406 on lb-dev-ppac-app: private IPs in snet-dev-ppac-gru-app-01 (see envs/dev output app_instance_private_ip)."
  default     = []
}
