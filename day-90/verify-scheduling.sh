#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 90: Node Affinity, Pod Affinity, Taints & Tolerations ==="

# Ensure kind cluster is running and ready
docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 30); do
  if kubectl get nodes >/dev/null 2>&1; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done

WORKER_NODE=$(kubectl get nodes --selector='!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
echo "Target Worker Node: ${WORKER_NODE}"

# Clean any leftover taint/namespace from previous runs
kubectl taint node "${WORKER_NODE}" dedicated=gpu-batch:NoSchedule- >/dev/null 2>&1 || true
kubectl delete ns day90-scheduling --ignore-not-found=true >/dev/null 2>&1 || true

# 1. Label worker node for Node Affinity & Pod Affinity demo
kubectl label node "${WORKER_NODE}" workload-tier=compute --overwrite

# Create namespace and deploy anchor + co-located web Pod first
kubectl apply -f day-90/scheduling-demo.yaml
kubectl delete pod day90-untolerated-pod day90-tolerated-pod -n day90-scheduling --ignore-not-found=true >/dev/null 2>&1 || true

kubectl wait -n day90-scheduling --for=condition=Ready \
  pod/day90-cache-anchor pod/day90-colocated-web \
  --timeout=120s

echo ""
echo "--- Step 1: Node Affinity & Pod Affinity (Co-located on ${WORKER_NODE}) ---"
kubectl get pods -n day90-scheduling -o wide

# 2. Taint worker node and test tolerated vs untolerated Pods
echo ""
echo "--- Step 2: Applying NoSchedule Taint on ${WORKER_NODE} ---"
kubectl taint node "${WORKER_NODE}" dedicated=gpu-batch:NoSchedule --overwrite

kubectl apply -f day-90/scheduling-demo.yaml
kubectl wait -n day90-scheduling --for=condition=Ready pod/day90-tolerated-pod --timeout=120s
sleep 4

echo ""
echo "--- Pod Scheduling Results (Tolerated=Running vs Untolerated=Pending) ---"
kubectl get pods -n day90-scheduling -o wide

UNTOLERATED_PHASE=$(kubectl get pod day90-untolerated-pod -n day90-scheduling -o jsonpath='{.status.phase}')
TOLERATED_NODE=$(kubectl get pod day90-tolerated-pod -n day90-scheduling -o jsonpath='{.spec.nodeName}')
WEB_NODE=$(kubectl get pod day90-colocated-web -n day90-scheduling -o jsonpath='{.spec.nodeName}')
CACHE_NODE=$(kubectl get pod day90-cache-anchor -n day90-scheduling -o jsonpath='{.spec.nodeName}')

[ "${CACHE_NODE}" = "${WORKER_NODE}" ]
[ "${WEB_NODE}" = "${CACHE_NODE}" ]
[ "${TOLERATED_NODE}" = "${WORKER_NODE}" ]
[ "${UNTOLERATED_PHASE}" = "Pending" ]

# Remove demo taint so worker node stays healthy for subsequent days
kubectl taint node "${WORKER_NODE}" dedicated=gpu-batch:NoSchedule- >/dev/null 2>&1 || true

echo ""
echo "SUCCESS: Node Affinity, Pod Affinity co-location, and Taints/Tolerations verified!"
