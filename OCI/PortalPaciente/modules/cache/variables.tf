variable "compartment_id" {
  type        = string
  description = "OCID of the compartment the cache cluster is created in."
}

variable "display_name" {
  type        = string
  description = "Cluster display name, e.g. rdis-prd-ppac-db."
}

variable "software_version" {
  type        = string
  description = "Engine version: REDIS_7_0, V7_0_5, VALKEY_7_2 or VALKEY_8_1."
  default     = "REDIS_7_0"
}

variable "cluster_mode" {
  type        = string
  description = "NONSHARDED or SHARDED."
  default     = "NONSHARDED"

  validation {
    condition     = contains(["NONSHARDED", "SHARDED"], var.cluster_mode)
    error_message = "cluster_mode must be NONSHARDED or SHARDED."
  }
}

variable "node_count" {
  type        = number
  description = "Total nodes (NONSHARDED) or nodes per shard (SHARDED)."
}

variable "node_memory_in_gbs" {
  type        = number
  description = "Memory per node (GB)."
}

variable "subnet_id" {
  type        = string
  description = "OCID of the private subnet for the cluster's endpoints."
}

variable "nsg_ids" {
  type        = list(string)
  description = "Optional NSG OCIDs for the cluster."
  default     = []
}

variable "freeform_tags" {
  type        = map(string)
  description = "Freeform tags (environment, project, owner, data-classification)."
  default     = {}
}
