resource "random_id" "run_id" {
  byte_length = 3
}

resource "local_file" "base_policy" {
  filename        = "${path.module}/generated/policy.json"
  file_permission = "0644"

  content = jsonencode({
    name     = "${local.name_prefix}-${random_id.run_id.hex}"
    replicas = var.replica_count
    labels   = local.common_tags
  })
}

data "local_file" "verified_policy" {
  filename   = local_file.base_policy.filename
  depends_on = [local_file.base_policy]
}

resource "local_file" "summary_report" {
  filename        = "${path.module}/generated/summary.txt"
  file_permission = "0644"

  content = join("\n", [
    "Name      : ${local.name_prefix}-${random_id.run_id.hex}",
    "Replicas  : ${var.replica_count}",
    "PolicySHA : ${data.local_file.verified_policy.content_sha256}"
  ])
}
