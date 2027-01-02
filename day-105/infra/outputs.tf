output "worker_files" {
  value = [for w in local_file.worker_nodes : w.filename]
}

output "service_keys" {
  value = sort(keys(local_file.service_manifests))
}

output "policy_sha256" {
  value = data.local_file.policy_snapshot.content_sha256
}
