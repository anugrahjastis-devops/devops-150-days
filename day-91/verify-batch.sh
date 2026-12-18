#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 91: Jobs & CronJobs ==="

# Ensure kind cluster is running and ready
docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 30); do
  if kubectl get nodes >/dev/null 2>&1; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done

kubectl delete ns day91-batch --ignore-not-found=true >/dev/null 2>&1 || true
kubectl apply -f day-91/jobs-cronjobs-demo.yaml

echo "--- Waiting for Parallel Batch Job (3 completions, 2 parallelism) ---"
kubectl wait -n day91-batch --for=condition=Complete job/day91-parallel-batch-job --timeout=120s

echo ""
echo "--- Triggering Manual Run from CronJob (day91-cleanup-cronjob) ---"
kubectl create job --from=cronjob/day91-cleanup-cronjob day91-manual-cron-run -n day91-batch
kubectl wait -n day91-batch --for=condition=Complete job/day91-manual-cron-run --timeout=90s

echo ""
echo "--- Jobs, CronJobs & Completed Pods in day91-batch ---"
kubectl get cronjobs,jobs,pods -n day91-batch -o wide

echo ""
echo "--- Sample Pod Logs ---"
FIRST_BATCH_POD=$(kubectl get pods -n day91-batch -l job-name=day91-parallel-batch-job -o jsonpath='{.items[0].metadata.name}')
CRON_POD=$(kubectl get pods -n day91-batch -l job-name=day91-manual-cron-run -o jsonpath='{.items[0].metadata.name}')
kubectl logs -n day91-batch "${FIRST_BATCH_POD}"
kubectl logs -n day91-batch "${CRON_POD}"

SUCCEEDED=$(kubectl get job day91-parallel-batch-job -n day91-batch -o jsonpath='{.status.succeeded}')
[ "${SUCCEEDED}" = "3" ]

echo ""
echo "SUCCESS: Parallel batch Job (3/3 completions) and CronJob execution verified!"
