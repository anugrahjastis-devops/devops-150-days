resource "random_id" "deployment_suffix" {
  byte_length = 4
}

resource "local_file" "infra_manifest" {
  filename        = "${path.module}/generated/cluster-metadata.json"
  file_permission = "0644"

  content = jsonencode({
    project       = "150-days-of-devops"
    phase         = "Phase 3 - Terraform & Ansible"
    day           = 101
    deployment_id = random_id.deployment_suffix.hex
    managed_by    = "terraform"
  })
}
