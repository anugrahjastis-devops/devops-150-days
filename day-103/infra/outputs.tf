output "service_token" {
  value = random_id.state_token.hex
}

output "config_file" {
  value = local_file.service_config.filename
}
