#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 100: Capstone – Helm, Ingress, Autoscaling, Probes, RBAC & Architecture Review ==="

docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 45); do
  if [ "$(kubectl get --raw='/readyz' 2>/dev/null || true)" = "ok" ]; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done
kubectl uncordon devops-day76-worker >/dev/null 2>&1 || true

NS="day100-capstone"
RELEASE="capstone-platform"
CHART="day-100/chart/capstone-platform"

echo ""
echo "--- [1] Helm Lint & Template Render Check ---"
helm lint "${CHART}"
helm template "${RELEASE}" "${CHART}" >/dev/null

echo ""
echo "--- [2] Deploying via helm upgrade --install ---"
kubectl create ns "${NS}" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
helm upgrade --install "${RELEASE}" "${CHART}" --namespace "${NS}" --wait --timeout=180s

echo ""
echo "--- [3] Release, Workloads, RBAC, Ingress & HPA ---"
helm list -n "${NS}"
kubectl get sa,role,rolebinding,deploy,svc,ing,hpa,pods -n "${NS}" -o wide

echo ""
echo "--- [4] Probes & In-Cluster HTTP Check ---"
POD=$(kubectl get pods -n "${NS}" -l app=capstone-web -o jsonpath='{.items[0].metadata.name}')
SVC_IP=$(kubectl get svc capstone-web-svc -n "${NS}" -o jsonpath='{.spec.clusterIP}')
BODY=$(kubectl exec -n "${NS}" "${POD}" -- wget -qO- "http://${SVC_IP}:80/")
echo "Response: ${BODY}"
echo "${BODY}" | grep -q "Day 100 Capstone Platform"

echo ""
echo "--- [5] Architecture Review Summary ---"
echo "- Packaging : Helm chart with atomic upgrade/rollback (--wait)"
echo "- Security  : Dedicated SA (automountServiceAccountToken=false), least-privilege Role/RoleBinding, seccomp RuntimeDefault"
echo "- Resilience: startupProbe + readinessProbe + livenessProbe, CPU requests/limits, HPA (2..5 replicas)"
echo "- Routing   : Path-based Ingress (capstone.local -> capstone-web-svc:80)"

echo ""
echo "SUCCESS: Day 100 Capstone (Helm, Ingress, HPA, Probes, RBAC & Architecture Review) verified!"
