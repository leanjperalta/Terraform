variable "compartment_id" {
  type        = string
  description = "OCID of the compartment the instance is created in."
}

variable "availability_domain" {
  type        = string
  description = "Availability domain name, e.g. 'xxxx:SA-SAOPAULO-1-AD-1'."
}

variable "display_name" {
  type        = string
  description = "Instance display name (naming convention: inst-<env>-<project>-<region>-<purpose>-<seq>)."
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
  description = "OCID of the image to boot from."
}

variable "subnet_id" {
  type        = string
  description = "OCID of the (private) subnet for the primary VNIC."
}

variable "state" {
  type        = string
  description = "Desired lifecycle state after creation: RUNNING or STOPPED."
  default     = "RUNNING"

  validation {
    condition     = contains(["RUNNING", "STOPPED"], var.state)
    error_message = "state must be RUNNING or STOPPED."
  }
}

variable "ssh_authorized_keys" {
  type        = string
  description = "Optional public SSH key(s) injected via instance metadata. null = rely on the image's own access setup."
  default     = null
}

variable "freeform_tags" {
  type        = map(string)
  description = "Freeform tags for the instance (environment, project, owner, data-classification)."
  default     = {}
}

variable "osmh_profile_id" {
  type        = string
  description = <<-EOT
    OCID of the OS Management Hub registration profile. When set, the
    "OS Management Hub Agent" plugin is enabled and the instance registers
    with this profile (via the OsmhProfile freeform tag). null = OSMH off.
    The profile must match the image's OS vendor/version/architecture.
  EOT
  default     = null
}
