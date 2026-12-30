# Day 102: Terraform Variables, Outputs, Data Sources & Locals

## Overview
Parameterised a Terraform configuration with input variable validation (`variables.tf`, `terraform.tfvars`), computed naming/tags (`locals.tf`), read-only state queries (`data.local_file`), and structured outputs (`outputs.tf`) (`day-102/verify-terraform-vars.sh`).

## Key Concepts Covered
- **Input Variables & Validation:** Enforced allowed environments (`dev`, `staging`, `prod`) and replica bounds via `validation` blocks.
- **Locals Composition:** Merged base metadata with `var.extra_labels` using `merge()` and built consistent resource prefixes.
- **Data Sources & Outputs:** Read back generated file checksums through a `data` source and exposed `resolved_name`, `common_tags`, and `datasource_policy_sha256`.
