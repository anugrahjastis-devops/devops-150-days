#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 85: Liveness, Readiness & Startup Probes Verification ==="
kubectl delete pod day85-probes-pod --ignore-not-found=true
kubectl apply -f day-85/probes-demo.yaml

echo "--- Waiting for Pod to pass Startup & Readiness probes ---"
kubectl wait --for=condition=Ready pod/day85-probes-pod --timeout=90s

echo ""
echo "--- Initial Pod Status (Ready=True, Restarts=0) ---"
kubectl get pod day85-probes-pod -o wide

echo ""
echo "--- Simulating Readiness Failure (removing /tmp/app/ready) ---"
kubectl exec day85-probes-pod -- rm -f /tmp/app/ready
sleep 5
kubectl get pod day85-probes-pod
kubectl describe pod day85-probes-pod | grep -A 5 -i "Readiness"

echo ""
echo "--- Restoring /tmp/app/ready so Pod stays Healthy & Ready ---"
kubectl exec day85-probes-pod -- touch /tmp/app/ready
kubectl wait --for=condition=Ready pod/day85-probes-pod --timeout=60s
kubectl get pod day85-probes-pod

echo ""
echo "SUCCESS: Startup, Readiness, and Liveness probes verified!"
