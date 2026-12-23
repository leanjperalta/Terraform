variable "tenancy_ocid" {
  type        = string
  description = "OCID of the tenancy. Dynamic groups always live at the tenancy level."
}

variable "dynamic_groups" {
  type = map(object({
    description   = string
    matching_rule = string
  }))
  description = "Map of dynamic group name => { description, matching_rule }."
  default     = {}
}

variable "policies" {
  type = map(object({
    compartment_id = string # compartment the policy is attached to (scope it as low as possible)
    description    = string
    statements     = list(string)
  }))
  description = "Map of policy name => { compartment_id, description, statements }."
  default     = {}
}

variable "freeform_tags" {
  type        = map(string)
  description = "Freeform tags applied to every IAM resource."
  default     = {}
}
