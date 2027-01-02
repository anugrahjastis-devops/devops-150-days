#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 105: Data Sources, count, for_each & Dynamic Blocks ==="

cd day-105/infra
rm -rf .terraform .terraform.lock.hcl terraform.tfstate terraform.tfstate.backup generated

echo ""
echo "--- [1] Init, Format & Validate ---"
terraform init -input=false >/dev/null
terraform fmt -check
terraform validate

echo ""
echo "--- [2] Apply Meta-Argument Resources ---"
terraform apply -auto-approve -input=false

echo ""
echo "--- [3] State Entries (count indices & for_each keys) ---"
terraform state list

echo ""
echo "--- [4] Outputs & Rendered Firewall Policy ---"
terraform output
echo ""
cat generated/firewall-policy.json
echo ""

echo ""
echo "SUCCESS: Terraform data sources, count, for_each, and dynamic policy generation verified!"
