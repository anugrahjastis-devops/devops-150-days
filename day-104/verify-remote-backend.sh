#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 104: Remote Backend, State Locking & State Security ==="

ROOT_DIR="$(pwd)"
STORE_DIR="${ROOT_DIR}/day-104/remote-store"
rm -rf "${STORE_DIR}" day-104/infra/.terraform day-104/infra/.terraform.lock.hcl day-104/infra/generated
mkdir -p "${STORE_DIR}"

python3 day-104/remote_backend_server.py "${STORE_DIR}" 18104 &
SERVER_PID=$!
trap 'kill "${SERVER_PID}" >/dev/null 2>&1 || true' EXIT
sleep 1

cd day-104/infra

echo ""
echo "--- [1] Initializing Remote HTTP Backend & Applying State ---"
terraform init -input=false >/dev/null
terraform apply -auto-approve -input=false

echo ""
echo "--- [2] Verifying Remote State Persistence & Sensitive Output Masking ---"
ls -lh "${STORE_DIR}/remote-terraform.tfstate"
terraform output
echo "File permission on generated secret file: $(stat -c '%a %n' generated/db-secret.env)"

echo ""
echo "--- [3] Simulating Concurrent State Lock Conflict & Recovery (force-unlock) ---"
LOCK_UUID="11111111-2222-3333-4444-555555555104"
cat << JSON > "${STORE_DIR}/remote-terraform.tfstate.lock"
{"ID":"${LOCK_UUID}","Operation":"OperationTypeApply","Info":"ci-runner-crashed","Who":"ci@day104","Version":"1.10.5","Created":"2027-01-01T00:00:00Z","Path":"tfstate"}
JSON

set +e
LOCK_ERR=$(terraform plan -input=false -no-color 2>&1)
PLAN_RC=$?
set -e
echo "${LOCK_ERR}" | grep -E '(Error acquiring the state lock|ID:|Who:|Operation:)'
[ "${PLAN_RC}" -ne 0 ]

echo ""
echo "-> Releasing stale lock via terraform force-unlock -force ${LOCK_UUID}..."
terraform force-unlock -force "${LOCK_UUID}"
terraform plan -detailed-exitcode

echo ""
echo "SUCCESS: Remote backend state storage, state locking conflict/force-unlock, and sensitive state security verified!"
