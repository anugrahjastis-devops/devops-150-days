#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 92: Helm Basics – Community Charts & Installation ==="

# 1. Install Helm v3 if not already present
if ! command -v helm >/dev/null 2>&1; then
  echo "--- Installing Helm CLI ---"
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
fi

helm version --short

# 2. Ensure kind cluster is running and ready
docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 30); do
  if kubectl get nodes >/dev/null 2>&1; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done

# 3. Add & update official community Helm repository (Bitnami)
echo ""
echo "--- Adding & Updating Bitnami Helm Repository ---"
helm repo add bitnami https://charts.bitnami.com/bitnami --force-update
helm repo update
helm search repo bitnami/nginx --versions | head -n 5

# 4. Install community chart into dedicated namespace with custom values
echo ""
echo "--- Installing Community Chart (day92-nginx) in day92-helm ---"
helm uninstall day92-nginx -n day92-helm >/dev/null 2>&1 || true
kubectl delete ns day92-helm --ignore-not-found=true >/dev/null 2>&1 || true

helm install day92-nginx bitnami/nginx \
  --namespace day92-helm \
  --create-namespace \
  -f day-92/nginx-values.yaml \
  --wait \
  --timeout 180s

echo ""
echo "--- Helm Release Status & Deployed Kubernetes Resources ---"
helm list -n day92-helm
helm status day92-nginx -n day92-helm
kubectl get deploy,svc,pods -n day92-helm -o wide

READY_REPLICAS=$(kubectl get deploy -n day92-helm -l app.kubernetes.io/instance=day92-nginx -o jsonpath='{.items[0].status.readyReplicas}')
[ "${READY_REPLICAS}" = "2" ]

echo ""
echo "SUCCESS: Helm CLI, Bitnami repo, community chart installation (2/2 replicas), and release status verified!"
