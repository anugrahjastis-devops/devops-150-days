resource "local_file" "worker_nodes" {
  count           = var.worker_count
  filename        = "${path.module}/generated/workers/worker-${count.index}.conf"
  file_permission = "0644"
  content         = "worker_id=${count.index}\nrole=compute\n"
}

resource "local_file" "service_manifests" {
  for_each        = var.services
  filename        = "${path.module}/generated/services/${each.key}.json"
  file_permission = "0644"
  content = jsonencode({
    service  = each.key
    port     = each.value.port
    protocol = each.value.protocol
  })
}

locals {
  rendered_rules = [
    for rule in var.ingress_rules : {
      name = rule.name
      cidr = rule.cidr
      port = rule.port
    }
  ]
}

resource "local_file" "firewall_policy" {
  filename        = "${path.module}/generated/firewall-policy.json"
  file_permission = "0644"
  content = jsonencode({
    policy = "day105-dynamic-ingress"
    rules = [
      for ingress in local.rendered_rules : {
        rule_name = ingress.name
        source    = ingress.cidr
        dest_port = ingress.port
      }
    ]
  })
}

data "local_file" "policy_snapshot" {
  filename   = local_file.firewall_policy.filename
  depends_on = [local_file.firewall_policy]
}
