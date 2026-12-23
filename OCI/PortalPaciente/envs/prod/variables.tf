variable "tenancy_ocid" {
  type        = string
  description = "OCID of the tenancy (used to look up availability domains)."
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

variable "app_compartment_id" {
  type        = string
  description = "OCID of cmp-prod-ppac-app. No default: must be supplied explicitly."
}

variable "app_subnet_id" {
  type        = string
  description = "OCID of snet-prd-ppac-gru-app-01 (172.25.2.0/24 in vcn-shr-net-prd-01, cmp-shr-network). Take it from the envs/network 'subnet_ids' output."
}

variable "app_image_id" {
  type        = string
  description = "OCID of the img-prd-ppac-app custom image (lives in cmp-dev-ppac-app)."
}

variable "ssh_authorized_keys" {
  type        = string
  description = "Optional public SSH key(s) for the instance. null = rely on the image's access setup."
  default     = null
}

variable "owner_tag" {
  type        = string
  description = "Value for the 'owner' freeform tag."
  default     = "platform-team"
}

variable "osmh_profile_id" {
  type        = string
  description = "OCID of the OS Management Hub registration profile for this env's app instance (must match the image OS/arch). null disables OSMH."
  default     = null
}

variable "app_lb_id" {
  type        = string
  description = "OCID of lb-prd-ppac-app (envs/network output load_balancer_ids). Pool instances join its backend set bs_lb_2026-1201-1406. No default: must be supplied explicitly."
}

variable "app_pool_min_size" {
  type        = number
  description = "Minimum instances in ipool-prod-ppac-app."
  default     = 1
}

variable "app_pool_max_size" {
  type        = number
  description = "Maximum instances in ipool-prod-ppac-app."
  default     = 3
}

variable "app_pool_initial_size" {
  type        = number
  description = "Instances created with ipool-prod-ppac-app."
  default     = 1
}

variable "db_compartment_id" {
  type        = string
  description = "OCID of cmp-prod-ppac-db. No default: must be supplied explicitly."
}

variable "db_subnet_id" {
  type        = string
  description = "OCID of snet-prd-ppac-gru-db-01 (172.25.4.0/24 in vcn-shr-net-prd-01, cmp-shr-network). Take it from the envs/network 'subnet_ids' output."
}

variable "db_admin_username" {
  type        = string
  description = "Admin user name for psql-prd-ppac-db."
}

variable "db_admin_password_secret_id" {
  type        = string
  description = "OCID of the OCI Vault secret holding the psql-prd-ppac-db admin password."
}

variable "db_admin_password_secret_version" {
  type        = string
  description = "Version number of the admin password Vault secret."
}
