locals {
  name_prefix = "${var.project_name}-${var.environment}-day102"

  common_tags = merge(
    {
      managed_by  = "terraform"
      phase       = "phase-3-iac"
      day         = "102"
      environment = var.environment
    },
    var.extra_labels
  )
}
