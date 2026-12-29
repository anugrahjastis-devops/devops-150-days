# Day 101: Terraform Setup, Providers, HCL Syntax & First Resource

## Overview
Configured Terraform CLI and built the first declarative Infrastructure-as-Code project using HCL (`versions.tf`, `main.tf`, `outputs.tf`) with `hashicorp/local` and `hashicorp/random` providers (`day-101/verify-terraform-basics.sh`).

## Key Concepts Covered
- **Provider Configuration & Lockfile:** Declared `required_providers` version constraints and initialized plugins with `.terraform.lock.hcl`.
- **HCL Validation & Formatting:** Verified clean syntax and schema integrity via `terraform fmt -check` and `terraform validate`.
- **Declarative Lifecycle & State:** Executed `terraform plan` -> `terraform apply`, inspected tracked resources via `terraform state list`, and verified `terraform output`.
