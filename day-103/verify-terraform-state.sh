#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 103: Terraform State, State Commands & Drift Detection ==="

cd day-103/infra
rm -rf .terraform .terraform.lock.hcl terraform.tfstate terraform.tfstate.backup generated

echo ""
echo "--- [1] Initial Apply & State Inspection (state list & state show) ---"
terraform init -input=false >/dev/null
terraform apply -auto-approve -input=false >/dev/null

terraform state list
echo ""
terraform state show local_file.service_config

echo ""
echo "--- [2] State Surgery: Renaming Resource via terraform state mv (Zero Recreate) ---"
sed -i 's/resource "local_file" "audit_note"/resource "local_file" "compliance_note"/' main.tf
terraform state mv local_file.audit_note local_file.compliance_note
terraform plan -detailed-exitcode

echo ""
echo "--- [3] Simulating External Configuration Drift ---"
echo "mode = hacked_manually" >> generated/app-config.ini
echo "[Drifted File Content]"
cat generated/app-config.ini

echo ""
echo "--- [4] Detecting Drift via terraform plan ---"
set +e
terraform plan -detailed-exitcode -no-color | grep -E '(will be updated in-place|content|Plan:)'
PLAN_EXIT=$?
set -e
echo "terraform plan exit code after drift: ${PLAN_EXIT} (2 = drift detected)"
[ "${PLAN_EXIT}" -eq 2 ]

echo ""
echo "--- [5] Remediating Drift via terraform apply ---"
terraform apply -auto-approve -input=false >/dev/null
echo "[Restored Desired State Content]"
cat generated/app-config.ini

# Restore original HCL file name so repo stays clean for re-runs
sed -i 's/resource "local_file" "compliance_note"/resource "local_file" "audit_note"/' main.tf
terraform state mv local_file.compliance_note local_file.audit_note >/dev/null

echo ""
echo "SUCCESS: Terraform state inspection, state mv refactoring, drift detection, and remediation verified!"
