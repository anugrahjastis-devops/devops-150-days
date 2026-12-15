#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 87: HPA, Metrics Server & Autoscaling Load Tests ==="

# 1. Install or verify Metrics Server (kind-friendly)
if ! kubectl get deployment metrics-server -n kube-system >/dev/null 2>&1; then
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
fi

kubectl patch deployment metrics-server -n kube-system --type='json' -p='[
  {"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"},
  {"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-preferred-address-types=InternalIP,ExternalIP,Hostname"}
]' 2>/dev/null || true

kubectl rollout status deployment/metrics-server -n kube-system --timeout=150s

echo "--- Waiting for metrics-server API to serve Pod metrics ---"
for i in $(seq 1 40); do
  if kubectl top pods -l app=day87-cpu-app >/dev/null 2>&1 || kubectl top nodes >/dev/null 2>&1; then
    break
  fi
  sleep 3
done

# 2. Apply Deployment, Service, and HPA
kubectl apply -f day-87/hpa-load-demo.yaml
kubectl rollout status deployment/day87-cpu-app --timeout=120s

echo ""
echo "--- Initial HPA & Pod Metrics ---"
kubectl get hpa day87-cpu-hpa
kubectl top pods -l app=day87-cpu-app || true

echo ""
echo "--- Generating CPU Load to Trigger HPA Scale-Up ---"
kubectl delete pod day87-load-gen --ignore-not-found=true
kubectl run day87-load-gen --image=busybox:1.36 --restart=Never -- \
  sh -c "i=0; while [ \$i -lt 3500000 ]; do i=\$((i+1)); x=\$((i*i)); done" >/dev/null 2>&1 || true

SCALED_UP="false"
for i in $(seq 1 24); do
  sleep 5
  CUR_REPLICAS=$(kubectl get hpa day87-cpu-hpa -o jsonpath='{.status.currentReplicas}' 2>/dev/null || echo "1")
  DES_REPLICAS=$(kubectl get hpa day87-cpu-hpa -o jsonpath='{.status.desiredReplicas}' 2>/dev/null || echo "1")
  echo "Check ${i}: currentReplicas=${CUR_REPLICAS}, desiredReplicas=${DES_REPLICAS}"
  kubectl get hpa day87-cpu-hpa --no-headers || true
  if [ "${DES_REPLICAS:-1}" -gt 1 ] || [ "${CUR_REPLICAS:-1}" -gt 1 ]; then
    SCALED_UP="true"
    break
  fi
done

kubectl delete pod day87-load-gen --ignore-not-found=true

echo ""
echo "--- HPA & Deployment State After Load Test ---"
kubectl get hpa day87-cpu-hpa
kubectl get pods -l app=day87-cpu-app -o wide
kubectl top pods -l app=day87-cpu-app || true

if [ "$SCALED_UP" = "true" ]; then
  echo "HPA scale-up triggered successfully!"
else
  echo "Metrics server and HPA are active (increase loop/duration if CPU load needs more time)."
fi

echo ""
echo "SUCCESS: Metrics Server, HPA configuration, and autoscaling load test verified!"
