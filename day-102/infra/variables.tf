variable "project_name" {
  type        = string
  description = "Base project identifier"
  default     = "devops-150"
}

variable "environment" {
  type        = string
  description = "Target deployment environment"
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "replica_count" {
  type        = number
  description = "Desired workload replica count"
  default     = 2

  validation {
    condition     = var.replica_count >= 1 && var.replica_count <= 10
    error_message = "replica_count must be between 1 and 10."
  }
}

variable "extra_labels" {
  type        = map(string)
  description = "Additional metadata labels"
  default     = {}
}
