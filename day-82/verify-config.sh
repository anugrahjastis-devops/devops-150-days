#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 82: ConfigMaps & Secrets Verification ==="
kubectl delete pod day82-config-pod --ignore-not-found=true
kubectl apply -f day-82/config-secret-demo.yaml

echo ""
echo "--- ConfigMap & Secret Resources ---"
kubectl get configmap day82-app-config -o yaml | grep -E "name:|APP_ENV:|LOG_LEVEL:|SERVICE_BANNER:"
kubectl get secret day82-app-secret

echo ""
echo "--- Waiting for day82-config-pod to Complete ---"
kubectl wait --for=jsonpath='{.status.phase}'=Succeeded pod/day82-config-pod --timeout=90s

echo ""
echo "--- Pod Output (Env + Volume Mounts) ---"
kubectl logs day82-config-pod

echo ""
echo "SUCCESS: ConfigMap and Secret injection via envFrom and volumeMounts verified!"
