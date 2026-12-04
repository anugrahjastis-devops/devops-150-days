#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 76: Kubernetes Cluster Verification ==="
kubectl cluster-info
echo ""
echo "--- Nodes ---"
kubectl get nodes -o wide
echo ""
echo "--- Control Plane & System Pods (kube-system) ---"
kubectl get pods -n kube-system
