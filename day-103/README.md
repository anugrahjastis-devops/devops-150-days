# Day 103: Terraform State, State Commands & Drift Detection

## Overview
Practiced Terraform state inspection, zero-recreate state refactoring (`terraform state mv`), external configuration drift detection, and automated state remediation (`day-103/verify-terraform-state.sh`).

## Key Concepts Covered
- **State Inspection:** Queried tracked addresses and resource metadata using `terraform state list` and `terraform state show`.
- **State Refactoring (`state mv`):** Renamed `local_file.audit_note` to `local_file.compliance_note` in state with zero infrastructure recreation (`Plan: 0 to add, 0 to change, 0 to destroy`).
- **Drift Detection & Remediation:** Injected an out-of-band edit into `generated/app-config.ini`, detected drift via `terraform plan -detailed-exitcode` (exit code `2`), and restored desired state via `terraform apply`.
