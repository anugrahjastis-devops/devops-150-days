#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 81: Ingress Controller, Host/Path Routing, TLS & cert-manager ==="

# 1. Install ingress-nginx (kind-compatible manifest)
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=180s

# 2. Install cert-manager
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/latest/download/cert-manager.yaml
kubectl wait --namespace cert-manager \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/instance=cert-manager \
  --timeout=180s

# 3. Ensure Day 80 ClusterIP service exists, then apply Day 81 manifests
kubectl apply -f day-80/services-web.yaml
kubectl apply -f day-81/ingress-tls.yaml
kubectl rollout status deployment/api-echo-deployment --timeout=120s
kubectl wait --for=condition=Ready certificate/day81-app-tls-cert --timeout=120s

echo ""
echo "--- cert-manager Certificate & TLS Secret ---"
kubectl get clusterissuer day81-selfsigned-issuer
kubectl get certificate day81-app-tls-cert
kubectl get secret day81-app-tls-secret

echo ""
echo "--- Ingress Resource ---"
kubectl get ingress day81-app-ingress -o wide

echo ""
echo "--- Host & Path Routing Test over HTTPS (inside cluster / controller) ---"
kubectl run ingress-tester --rm -i --restart=Never --image=curlimages/curl:8.10.1 -- \
  sh -c "curl -sk --resolve app.local.dev:443:127.0.0.1 https://app.local.dev/ | head -n 5 && \
         echo '---' && \
         curl -sk --resolve app.local.dev:443:127.0.0.1 https://app.local.dev/api/health"

echo ""
echo "SUCCESS: ingress-nginx, cert-manager TLS cert, and host/path routing verified!"
