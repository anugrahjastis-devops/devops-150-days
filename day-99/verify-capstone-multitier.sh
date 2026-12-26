#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 99: Capstone – Multi-Tier Application (Frontend + API + DB) on Kubernetes ==="

docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 45); do
  if [ "$(kubectl get --raw='/readyz' 2>/dev/null || true)" = "ok" ]; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done
kubectl uncordon devops-day76-worker >/dev/null 2>&1 || true

NS="day99-capstone"
kubectl delete ns "${NS}" --ignore-not-found=true >/dev/null 2>&1 || true

echo ""
echo "--- [1] Deploying 3-Tier Stack (Config/Secrets -> PostgreSQL StatefulSet -> Backend API -> Frontend -> NetworkPolicy) ---"
kubectl apply -f day-99/manifests/

kubectl rollout status statefulset/postgres-db -n "${NS}" --timeout=150s
kubectl rollout status deployment/backend-api -n "${NS}" --timeout=180s
kubectl rollout status deployment/frontend-web -n "${NS}" --timeout=120s

echo ""
echo "--- [2] Multi-Tier Workloads, Services, PVC & NetworkPolicy ---"
kubectl get statefulset,deploy,pods,svc,pvc,netpol -n "${NS}" -o wide

echo ""
echo "--- [3] End-to-End 3-Tier Request Flow (Frontend -> Reverse Proxy /api/tasks -> Backend API -> PostgreSQL) ---"
FE_POD=$(kubectl get pods -n "${NS}" -l app=frontend-web -o jsonpath='{.items[0].metadata.name}')
FE_HTML=$(kubectl exec -n "${NS}" "${FE_POD}" -- wget -qO- http://frontend-web-svc.day99-capstone.svc.cluster.local/)
echo "Frontend Root : ${FE_HTML}"
echo "${FE_HTML}" | grep -q "Day 99 Multi-Tier Capstone"

API_JSON=$(kubectl exec -n "${NS}" "${FE_POD}" -- wget -qO- http://frontend-web-svc.day99-capstone.svc.cluster.local/api/tasks)
echo "3-Tier DB JSON: ${API_JSON}"
echo "${API_JSON}" | grep -q "Enforce DB NetworkPolicy Isolation"

echo ""
echo "--- [4] Zero-Trust NetworkPolicy Verification (Frontend -> DB Direct Access Blocked) ---"
if kubectl exec -n "${NS}" "${FE_POD}" -- nc -zv -w 3 postgres-svc.day99-capstone.svc.cluster.local 5432 >/dev/null 2>&1; then
  echo "ERROR: Frontend should NOT be able to reach PostgreSQL directly!"
  exit 1
else
  echo "VERIFIED: Direct Frontend -> PostgreSQL:5432 connection blocked by NetworkPolicy!"
fi

echo ""
echo "SUCCESS: 3-Tier Multi-Tier Capstone (Frontend + API + PostgreSQL StatefulSet + PVC + NetworkPolicy) verified!"
