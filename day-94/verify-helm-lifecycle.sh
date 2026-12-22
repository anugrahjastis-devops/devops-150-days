#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 94: Helm Releases, Upgrades, Rollbacks & Environment Values ==="

docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 30); do
  if kubectl get nodes >/dev/null 2>&1; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done

NS="day94-helm-lifecycle"
REL="day94-webapp"
CHART="day-93/webapp-chart"

helm uninstall "${REL}" -n "${NS}" >/dev/null 2>&1 || true
kubectl delete ns "${NS}" --ignore-not-found=true >/dev/null 2>&1 || true

# 1. Revision 1: DEV
echo ""
echo "--- Revision 1: Installing with values-dev.yaml (1 replica) ---"
helm install "${REL}" "${CHART}" --namespace "${NS}" --create-namespace -f day-94/values-dev.yaml --wait --timeout 120s
SVC_IP=$(kubectl get svc "${REL}-webapp-chart-svc" -n "${NS}" -o jsonpath='{.spec.clusterIP}')
POD_NAME=$(kubectl get pods -n "${NS}" -l app.kubernetes.io/instance="${REL}" -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n "${NS}" "${POD_NAME}" -- wget -qO- "http://${SVC_IP}:80" | grep -q "DEV Environment"
echo "Rev 1 Verified -> Replicas: $(kubectl get deploy "${REL}-webapp-chart" -n "${NS}" -o jsonpath='{.status.readyReplicas}') | Banner: DEV Environment"

# 2. Revision 2: PROD
echo ""
echo "--- Revision 2: Upgrading to values-prod.yaml (3 replicas) ---"
helm upgrade "${REL}" "${CHART}" --namespace "${NS}" -f day-94/values-prod.yaml --wait --timeout 120s
POD_NAME=$(kubectl get pods -n "${NS}" -l app.kubernetes.io/instance="${REL}" -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n "${NS}" "${POD_NAME}" -- wget -qO- "http://${SVC_IP}:80" | grep -q "PROD Environment"
echo "Rev 2 Verified -> Replicas: $(kubectl get deploy "${REL}-webapp-chart" -n "${NS}" -o jsonpath='{.status.readyReplicas}') | Banner: PROD Environment"

# 3. Revision 3: Faulty config upgrade (--set)
echo ""
echo "--- Revision 3: Simulating Faulty Config Upgrade (--set) ---"
helm upgrade "${REL}" "${CHART}" --namespace "${NS}" -f day-94/values-prod.yaml \
  --set config.bannerMessage="BROKEN-RELEASE-CONFIG" --set replicaCount=1 --wait --timeout 120s
POD_NAME=$(kubectl get pods -n "${NS}" -l app.kubernetes.io/instance="${REL}" -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n "${NS}" "${POD_NAME}" -- wget -qO- "http://${SVC_IP}:80" | grep -q "BROKEN-RELEASE-CONFIG"
echo "Rev 3 Simulated Bad Config -> Banner: BROKEN-RELEASE-CONFIG"

# 4. Revision 4: Rollback to Revision 2
echo ""
echo "--- Revision 4: Rolling Back to Healthy Revision 2 ---"
helm rollback "${REL}" 2 --namespace "${NS}" --wait --timeout 120s
POD_NAME=$(kubectl get pods -n "${NS}" -l app.kubernetes.io/instance="${REL}" -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n "${NS}" "${POD_NAME}" -- wget -qO- "http://${SVC_IP}:80" | grep -q "PROD Environment"

echo ""
echo "--- Helm Release Revision History ---"
helm history "${REL}" -n "${NS}"

echo ""
echo "--- Final Rolled-Back Deployment & Pods ---"
kubectl get deploy,pods -n "${NS}" -o wide

READY_FINAL=$(kubectl get deploy "${REL}-webapp-chart" -n "${NS}" -o jsonpath='{.status.readyReplicas}')
[ "${READY_FINAL}" = "3" ]

echo ""
echo "SUCCESS: Helm multi-env values, upgrade, history tracking, and rollback to Revision 2 verified!"
