#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 102: Terraform Variables, Outputs, Data Sources & Locals ==="

cd day-102/infra
rm -rf .terraform .terraform.lock.hcl terraform.tfstate terraform.tfstate.backup generated

echo ""
echo "--- [1] Init, Format & Validate ---"
terraform init -input=false >/dev/null
terraform fmt -check
terraform validate

echo ""
echo "--- [2] Plan & Apply with terraform.tfvars ---"
terraform plan -var-file=terraform.tfvars -out=tfplan -input=false
terraform apply -input=false tfplan
rm -f tfplan

echo ""
echo "--- [3] Outputs & Data Source Read-Back ---"
terraform output
echo ""
echo "--- [4] Generated Summary ---"
cat generated/summary.txt
echo ""

echo ""
echo "SUCCESS: Terraform variables, validation, locals, data sources, and outputs verified!"
