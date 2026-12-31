resource "random_id" "state_token" {
  byte_length = 4
}

resource "local_file" "service_config" {
  filename        = "${path.module}/generated/app-config.ini"
  file_permission = "0644"

  content = <<-EOT
    [service]
    name = day103-state-service
    token = ${random_id.state_token.hex}
    mode = strict
  EOT
}

resource "local_file" "audit_note" {
  filename        = "${path.module}/generated/audit.txt"
  file_permission = "0644"
  content         = "Managed by Terraform State Lab (Day 103)\n"
}
