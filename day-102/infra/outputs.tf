output "resolved_name" {
  description = "Computed resource name from locals and random_id"
  value       = "${local.name_prefix}-${random_id.run_id.hex}"
}

output "common_tags" {
  description = "Merged tags map from locals"
  value       = local.common_tags
}

output "datasource_policy_sha256" {
  description = "Checksum read back via data.local_file source"
  value       = data.local_file.verified_policy.content_sha256
}

output "summary_path" {
  description = "Path to generated summary report"
  value       = local_file.summary_report.filename
}
