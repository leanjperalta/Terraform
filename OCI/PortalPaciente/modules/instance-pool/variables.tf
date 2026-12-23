variable "compartment_id" {
  type        = string
  description = "OCID of the compartment for the instance configuration, pool, autoscaling configuration and instances."
}

variable "availability_domains" {
  type        = list(string)
  description = "Availability domain names the pool places instances in (one placement configuration each)."
}

variable "subnet_id" {
  type        = string
  description = "OCID of the (private) subnet for the instances' primary VNIC."
}

# --- Instance configuration --------------------------------------------------

variable "instance_configuration_name" {
  type        = string
  description = "Instance configuration display name, e.g. icfg-prod-ppac-app."
}

variable "shape" {
  type        = string
  description = "Compute shape, e.g. VM.Standard.E5.Flex."
}

variable "ocpus" {
  type        = number
  description = "OCPUs for a Flex shape."
}

variable "memory_in_gbs" {
  type        = number
  description = "Memory (GB) for a Flex shape."
}

variable "image_id" {
  type        = string
  description = "OCID of the image instances boot from."
}

variable "ssh_authorized_keys" {
  type        = string
  description = "Optional public SSH key(s) injected via metadata. null = rely on the image's own access setup."
  default     = null
}

variable "osmh_profile_id" {
  type        = string
  description = "OCID of the OS Management Hub registration profile. null = OSMH plugin off."
  default     = null
}

# --- Instance pool -----------------------------------------------------------

variable "instance_pool_name" {
  type        = string
  description = "Instance pool display name, e.g. ipool-prod-ppac-app."
}

variable "instance_display_name_formatter" {
  type        = string
  description = "Display name formatter for pool instances; may use $${launchCount}."
  default     = null
}

variable "instance_hostname_formatter" {
  type        = string
  description = "Hostname formatter for pool instances; may use $${launchCount}."
  default     = null
}

variable "load_balancer" {
  type = object({
    load_balancer_id = string
    backend_set_name = string
    port             = number
  })
  description = "Optional LB backend set the pool registers its instances in. null = no LB attachment."
  default     = null
}

variable "pre_termination" {
  type = object({
    timeout_in_seconds         = number
    preserve_boot_volume_mode  = optional(string, "DELETE_ALWAYS")
    preserve_block_volume_mode = optional(string, "DELETE_ALWAYS")
  })
  description = <<-EOT
    Pool lifecycle management: pre-termination action. When set, an instance
    being terminated (scale-in, pool resize) waits up to timeout_in_seconds
    (0-7200) for a termination-proceed signal before it is removed.
    Volume modes: PRESERVE_ALWAYS, PRESERVE_ON_TIMEOUT or DELETE_ALWAYS.
    null = pre-termination disabled.
  EOT
  default     = null

  validation {
    condition = var.pre_termination == null ? true : (
      var.pre_termination.timeout_in_seconds >= 0 && var.pre_termination.timeout_in_seconds <= 7200 &&
      contains(["PRESERVE_ALWAYS", "PRESERVE_ON_TIMEOUT", "DELETE_ALWAYS"], var.pre_termination.preserve_boot_volume_mode) &&
      contains(["PRESERVE_ALWAYS", "PRESERVE_ON_TIMEOUT", "DELETE_ALWAYS"], var.pre_termination.preserve_block_volume_mode)
    )
    error_message = "pre_termination.timeout_in_seconds must be 0-7200 and volume modes PRESERVE_ALWAYS, PRESERVE_ON_TIMEOUT or DELETE_ALWAYS."
  }
}

# --- Autoscaling -------------------------------------------------------------

variable "autoscaling_name" {
  type        = string
  description = "Autoscaling configuration display name, e.g. scal-prd-ppac-app."
}

variable "autoscaling_policy_name" {
  type        = string
  description = "Display name of the threshold autoscaling policy, e.g. scal-ply-prd-ppac-app."
}

variable "min_size" {
  type        = number
  description = "Minimum number of instances."
}

variable "max_size" {
  type        = number
  description = "Maximum number of instances."
}

variable "initial_size" {
  type        = number
  description = "Instances created with the pool (between min_size and max_size)."
}

variable "scaling_metric" {
  type        = string
  description = "Metric for the threshold policy: CPU_UTILIZATION or MEMORY_UTILIZATION."
  default     = "CPU_UTILIZATION"

  validation {
    condition     = contains(["CPU_UTILIZATION", "MEMORY_UTILIZATION"], var.scaling_metric)
    error_message = "scaling_metric must be CPU_UTILIZATION or MEMORY_UTILIZATION."
  }
}

variable "scale_out_threshold" {
  type        = number
  description = "Scale out by one instance when the metric is above this percentage."
  default     = 70
}

variable "scale_in_threshold" {
  type        = number
  description = "Scale in by one instance when the metric is below this percentage."
  default     = 30
}

variable "cool_down_in_seconds" {
  type        = number
  description = "Minimum time between scaling actions (OCI minimum 300)."
  default     = 300
}

variable "freeform_tags" {
  type        = map(string)
  description = "Freeform tags (environment, project, owner, data-classification) for every resource and instance."
  default     = {}
}
