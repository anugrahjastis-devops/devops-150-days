#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 101: Terraform Setup, Providers, HCL Syntax & First Resource ==="

echo ""
echo "--- [1] Terraform CLI Version ---"
terraform version

cd day-101/infra
rm -rf .terraform .terraform.lock.hcl terraform.tfstate terraform.tfstate.backup generated

echo ""
echo "--- [2] Initializing Providers (terraform init) ---"
terraform init -input=false

echo ""
echo "--- [3] Formatting & Validating HCL (terraform fmt & validate) ---"
terraform fmt -check
terraform validate

echo ""
echo "--- [4] Execution Plan & Apply (terraform plan & apply) ---"
terraform plan -out=tfplan -input=false
terraform apply -input=false tfplan
rm -f tfplan

echo ""
echo "--- [5] State Inspection & Outputs ---"
terraform state list
terraform output
cat generated/cluster-metadata.json
echo ""

echo ""
echo "SUCCESS: Terraform setup, providers, HCL validation, state tracking, and first resource verified!"
