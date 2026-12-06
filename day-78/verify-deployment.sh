#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 78: ReplicaSets & Deployments Verification ==="
kubectl apply -f day-78/deployment-web.yaml
kubectl rollout status deployment/web-app-deployment --timeout=90s

echo ""
echo "--- Initial Deployment & ReplicaSet (replicas=2) ---"
kubectl get deployment web-app-deployment -o wide
kubectl get replicaset -l app=web-app
kubectl get pods -l app=web-app -o wide

echo ""
echo "--- Scaling Deployment to 4 Replicas ---"
kubectl scale deployment/web-app-deployment --replicas=4
kubectl rollout status deployment/web-app-deployment --timeout=90s
kubectl get pods -l app=web-app -o wide

echo ""
echo "--- Self-Healing Test (Deleting 1 Pod) ---"
FIRST_POD=$(kubectl get pods -l app=web-app -o jsonpath='{.items[0].metadata.name}')
kubectl delete pod "$FIRST_POD"
sleep 2
kubectl get pods -l app=web-app -o wide
kubectl rollout status deployment/web-app-deployment --timeout=90s
