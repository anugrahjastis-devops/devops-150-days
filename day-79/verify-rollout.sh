#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 79: Rolling Updates & Rollbacks Verification ==="
kubectl apply -f day-79/deployment-rolling.yaml
kubectl rollout status deployment/web-app-deployment --timeout=120s

kubectl annotate deployment/web-app-deployment \
  kubernetes.io/change-cause="Revision 1: Deploy nginx:1.27-alpine" --overwrite

echo ""
echo "--- Initial Revision History ---"
kubectl rollout history deployment/web-app-deployment

echo ""
echo "--- Rolling Update to nginx:1.27.2-alpine ---"
kubectl set image deployment/web-app-deployment nginx=nginx:1.27.2-alpine
kubectl annotate deployment/web-app-deployment \
  kubernetes.io/change-cause="Revision 2: Rolling update to nginx:1.27.2-alpine" --overwrite
kubectl rollout status deployment/web-app-deployment --timeout=120s

echo ""
echo "--- ReplicaSets & Pods After Rolling Update ---"
kubectl get replicaset -l app=web-app
kubectl get pods -l app=web-app -o wide

echo ""
echo "--- Rollout History Before Rollback ---"
kubectl rollout history deployment/web-app-deployment

echo ""
echo "--- Rollback to Previous Revision ---"
kubectl rollout undo deployment/web-app-deployment
kubectl rollout status deployment/web-app-deployment --timeout=120s

echo ""
echo "--- Final Deployment, ReplicaSets & History ---"
kubectl get deployment web-app-deployment -o wide
kubectl get replicaset -l app=web-app
kubectl rollout history deployment/web-app-deployment
