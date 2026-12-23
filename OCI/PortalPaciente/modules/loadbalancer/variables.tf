variable "compartment_id" {
  type        = string
  description = "OCID of the compartment the load balancer is created in."
}

variable "display_name" {
  type        = string
  description = "Load balancer display name, e.g. lb-prd-ppac-app."
}

variable "subnet_id" {
  type        = string
  description = "OCID of the subnet the load balancer is placed in (regional subnet)."
}

variable "is_private" {
  type        = bool
  description = "true = private LB (no public IP). Defaults to private; set false explicitly for an internet-facing LB."
  default     = true
}

variable "network_security_group_ids" {
  type        = list(string)
  description = "Optional NSG OCIDs attached to the load balancer."
  default     = []
}

variable "min_bandwidth_mbps" {
  type        = number
  description = "Flexible shape minimum bandwidth (Mbps)."
}

variable "max_bandwidth_mbps" {
  type        = number
  description = "Flexible shape maximum bandwidth (Mbps)."

  validation {
    condition     = var.max_bandwidth_mbps >= 10 && var.max_bandwidth_mbps <= 8000
    error_message = "max_bandwidth_mbps must be between 10 and 8000."
  }
}

variable "is_delete_protection_enabled" {
  type        = bool
  description = "Blocks deletion of the LB until this is turned off (there is no remote-state safety net)."
  default     = false
}

variable "request_id_header" {
  type        = string
  description = "Header the LB stamps on every HTTP request/response with a unique request ID. null = Request ID feature off."
  default     = "X-Request-Id"
}

# --- Backend set -----------------------------------------------------------

variable "backend_set_name" {
  type        = string
  description = "Backend set name."
}

variable "backend_set_policy" {
  type        = string
  description = "Load balancing policy: ROUND_ROBIN (weighted round robin), LEAST_CONNECTIONS or IP_HASH."
  default     = "ROUND_ROBIN"

  validation {
    condition     = contains(["ROUND_ROBIN", "LEAST_CONNECTIONS", "IP_HASH"], var.backend_set_policy)
    error_message = "backend_set_policy must be ROUND_ROBIN, LEAST_CONNECTIONS or IP_HASH."
  }
}

variable "health_checker" {
  type = object({
    protocol    = optional(string, "HTTP")
    port        = optional(number, 80)
    url_path    = optional(string, "/")
    return_code = optional(number, 200)
  })
  description = "Backend set health check."
  default     = {}
}

variable "backends" {
  type = list(object({
    ip_address = string
    port       = number
    weight     = optional(number, 1)
  }))
  description = "Backend servers (private IPs of the app tier). Weight is used by the ROUND_ROBIN (weighted) policy."
  default     = []
}

# --- Listeners -------------------------------------------------------------

variable "https_listener_name" {
  type        = string
  description = "Name of the HTTPS (443) listener."
}

variable "http_listener_name" {
  type        = string
  description = "Name of the HTTP (80) listener."
}

variable "http_redirect_to_https" {
  type        = bool
  description = "true = the HTTP listener only 301-redirects to HTTPS (patient data never served over plain HTTP)."
  default     = true
}

variable "certificate_ids" {
  type        = list(string)
  description = <<-EOT
    OCIDs of OCI Certificates service certificates for the HTTPS listener.
    Using the Certificates service (instead of oci_load_balancer_certificate)
    keeps the private key out of Terraform state.
  EOT

  validation {
    condition     = length(var.certificate_ids) > 0
    error_message = "At least one certificate OCID is required for the HTTPS listener."
  }
}

variable "ssl_cipher_suite_name" {
  type        = string
  description = "Cipher suite for the HTTPS listener."
  default     = "oci-default-ssl-cipher-suite-v1"
}

variable "ssl_protocols" {
  type        = list(string)
  description = "TLS versions accepted by the HTTPS listener."
  default     = ["TLSv1.2"]
}

variable "freeform_tags" {
  type        = map(string)
  description = "Freeform tags (environment, project, owner, data-classification)."
  default     = {}
}
