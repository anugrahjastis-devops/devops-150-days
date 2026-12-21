#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 93: Custom Helm Charts – Chart.yaml, values.yaml & Templates ==="

# Ensure kind cluster is running and ready
docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 30); do
  if kubectl get nodes >/dev/null 2>&1; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done

echo ""
echo "--- Step 1: Linting Custom Helm Chart ---"
helm lint day-93/webapp-chart

echo ""
echo "--- Step 2: Rendering Templates Locally (helm template) ---"
helm template day93-app day-93/webapp-chart --namespace day93-custom-helm | head -n 30

echo ""
echo "--- Step 3: Installing Custom Chart into day93-custom-helm ---"
helm uninstall day93-app -n day93-custom-helm >/dev/null 2>&1 || true
kubectl delete ns day93-custom-helm --ignore-not-found=true >/dev/null 2>&1 || true

helm install day93-app day-93/webapp-chart \
  --namespace day93-custom-helm \
  --create-namespace \
  --wait \
  --timeout 120s

echo ""
echo "--- Deployed Helm Release & Kubernetes Objects ---"
helm list -n day93-custom-helm
kubectl get deploy,svc,cm,pods -n day93-custom-helm -o wide

echo ""
echo "--- Verifying Rendered ConfigMap HTML via In-Cluster HTTP Check ---"
SVC_IP=$(kubectl get svc day93-app-webapp-chart-svc -n day93-custom-helm -o jsonpath='{.spec.clusterIP}')
HTTP_BODY=$(kubectl run day93-http-check --rm -i --restart=Never -n day93-custom-helm \
  --image=busybox:1.36 -- \
  wget -qO- "http://${SVC_IP}:80")

echo "${HTTP_BODY}"
echo "${HTTP_BODY}" | grep -q "Hello from Day 93 Custom Helm Chart!"

echo ""
echo "SUCCESS: Custom Helm chart linted, rendered, installed, and verified via HTTP response!"
