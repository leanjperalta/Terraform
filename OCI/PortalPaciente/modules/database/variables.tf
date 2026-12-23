variable "compartment_id" {
  type        = string
  description = "OCID of the compartment the DB system is created in."
}

variable "display_name" {
  type        = string
  description = "DB system display name, e.g. psql-prd-ppac-db."
}

variable "description" {
  type        = string
  description = "DB system description."
  default     = null
}

variable "db_version" {
  type        = string
  description = "PostgreSQL major version, e.g. \"16\". OCI manages the minor version."
}

variable "shape" {
  type        = string
  description = "DB system shape."
  default     = "PostgreSQL.VM.Standard.E5.Flex"
}

variable "ocpu_count" {
  type        = number
  description = "OCPUs per node."
}

variable "memory_in_gbs" {
  type        = number
  description = "Memory (GB) per node."
}

variable "instance_count" {
  type        = number
  description = "Number of nodes (1 = single node, standalone)."
  default     = 1
}

variable "iops" {
  type        = number
  description = "Storage performance tier (guaranteed IOPS), e.g. 75000."
}

variable "subnet_id" {
  type        = string
  description = "OCID of the private DB subnet."
}

variable "nsg_ids" {
  type        = list(string)
  description = "Optional NSG OCIDs for the DB endpoints."
  default     = []
}

variable "is_reader_endpoint_enabled" {
  type        = bool
  description = "Create a reader (read-only) endpoint in addition to the primary endpoint."
  default     = false
}

variable "admin_username" {
  type        = string
  description = "Admin user name."
}

variable "admin_password_secret_id" {
  type        = string
  description = "OCID of the OCI Vault secret holding the admin password (keeps it out of Terraform files and state)."
}

variable "admin_password_secret_version" {
  type        = string
  description = "Version number of the Vault secret to use."
}

variable "backup_retention_days" {
  type        = number
  description = "Daily automated backups are kept this many days (1-35)."

  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 35
    error_message = "backup_retention_days must be between 1 and 35."
  }
}

variable "backup_start" {
  type        = string
  description = "UTC time (HH:MM) the daily backup starts."
  default     = "03:00"
}

variable "freeform_tags" {
  type        = map(string)
  description = "Freeform tags (environment, project, owner, data-classification)."
  default     = {}
}
