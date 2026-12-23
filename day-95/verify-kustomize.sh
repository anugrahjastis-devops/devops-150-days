#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 95: Kustomize – Base & Overlays ==="

docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 30); do
  if kubectl get nodes >/dev/null 2>&1; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done

echo ""
echo "--- Step 1: Previewing Rendered Prod Overlay (kubectl kustomize) ---"
kubectl kustomize day-95/overlays/prod | head -n 35

echo ""
echo "--- Step 2: Applying DEV & PROD Overlays (kubectl apply -k) ---"
kubectl delete ns day95-kustomize-dev day95-kustomize-prod --ignore-not-found=true >/dev/null 2>&1 || true
kubectl create ns day95-kustomize-dev
kubectl create ns day95-kustomize-prod

kubectl apply -k day-95/overlays/dev
kubectl apply -k day-95/overlays/prod

kubectl rollout status deployment/dev-web-portal -n day95-kustomize-dev --timeout=120s
kubectl rollout status deployment/prod-web-portal -n day95-kustomize-prod --timeout=120s

echo ""
echo "--- DEV Overlay Resources (day95-kustomize-dev) ---"
kubectl get deploy,svc,cm,pods -n day95-kustomize-dev -o wide

echo ""
echo "--- PROD Overlay Resources (day95-kustomize-prod) ---"
kubectl get deploy,svc,cm,pods -n day95-kustomize-prod -o wide

echo ""
echo "--- Verifying Rendered ConfigMap HTML via In-Cluster HTTP Check ---"
DEV_SVC_IP=$(kubectl get svc dev-web-portal-svc -n day95-kustomize-dev -o jsonpath='{.spec.clusterIP}')
DEV_POD=$(kubectl get pods -n day95-kustomize-dev -l app=web-portal -o jsonpath='{.items[0].metadata.name}')
DEV_HTML=$(kubectl exec -n day95-kustomize-dev "${DEV_POD}" -- wget -qO- "http://${DEV_SVC_IP}:80")
echo "DEV Response : ${DEV_HTML}"
echo "${DEV_HTML}" | grep -q "DEV Overlay"

PROD_SVC_IP=$(kubectl get svc prod-web-portal-svc -n day95-kustomize-prod -o jsonpath='{.spec.clusterIP}')
PROD_POD=$(kubectl get pods -n day95-kustomize-prod -l app=web-portal -o jsonpath='{.items[0].metadata.name}')
PROD_HTML=$(kubectl exec -n day95-kustomize-prod "${PROD_POD}" -- wget -qO- "http://${PROD_SVC_IP}:80")
echo "PROD Response: ${PROD_HTML}"
echo "${PROD_HTML}" | grep -q "PROD Overlay"

PROD_READY=$(kubectl get deploy prod-web-portal -n day95-kustomize-prod -o jsonpath='{.status.readyReplicas}')
[ "${PROD_READY}" = "3" ]

echo ""
echo "SUCCESS: Kustomize base & dev/prod overlays built, applied, and verified!"
