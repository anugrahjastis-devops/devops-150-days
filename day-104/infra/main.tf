variable "db_master_password" {
  type        = string
  description = "Sensitive database secret masked in CLI output"
  sensitive   = true
  default     = "UltraSecretRemoteStatePass104!"
}

resource "random_id" "backend_epoch" {
  byte_length = 4
}

resource "local_sensitive_file" "db_secret_config" {
  filename        = "${path.module}/generated/db-secret.env"
  file_permission = "0600"
  content         = "DB_PASSWORD=${var.db_master_password}\nEPOCH=${random_id.backend_epoch.hex}\n"
}

output "backend_epoch" {
  value = random_id.backend_epoch.hex
}

output "masked_db_password" {
  value     = var.db_master_password
  sensitive = true
}
