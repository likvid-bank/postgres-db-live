variable "workspace_identifier" {
  type        = string
  nullable    = false
  description = "meshStack workspace of the building block."
}

variable "project_identifier" {
  type        = string
  nullable    = false
  description = "meshStack project of the building block."
}

variable "platform_tenant_id" {
  type        = string
  nullable    = false
  description = "Namespace of the tenant. The Secret goes into it."
}

variable "landing_zone_identifier" {
  type        = string
  nullable    = false
  description = "Landing zone of the tenant. It selects the shared PostgreSQL instance."

  validation {
    condition     = contains(["ske-namespace-dev", "ske-namespace-prod", "ske-deep-dive-dev", "ske-deep-dive-prod"], var.landing_zone_identifier)
    error_message = "Only the landing zones ske-namespace-dev, ske-namespace-prod, ske-deep-dive-dev and ske-deep-dive-prod are supported."
  }
}

variable "enable_audit" {
  type        = bool
  default     = false
  description = "Audit logging for the database. It has no effect yet."
}
