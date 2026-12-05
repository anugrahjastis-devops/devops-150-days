#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 77: Pods, Labels, Selectors & Multi-Container Verification ==="
kubectl apply -f day-77/pod-multi-container.yaml
kubectl wait --for=condition=Ready pod/order-service-pod --timeout=60s

echo ""
echo "--- Pods with Labels ---"
kubectl get pods --show-labels

echo ""
echo "--- Selector Query (app=order-service,tier=backend) ---"
kubectl get pods -l 'app=order-service,tier in (backend,api)' -o wide

echo ""
echo "--- Init Container Logs ---"
kubectl logs order-service-pod -c init-setup

echo ""
echo "--- Main App Container Logs ---"
kubectl logs order-service-pod -c app-container --tail=5

echo ""
echo "--- Sidecar Container Logs ---"
kubectl logs order-service-pod -c log-sidecar --tail=5
