#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 84: StatefulSets & Headless Services Verification ==="
kubectl apply -f day-84/statefulset-headless.yaml

echo "--- Waiting for StatefulSet Pods & PVCs ---"
kubectl rollout status statefulset/web-stateful --timeout=150s
kubectl wait --for=jsonpath='{.status.phase}'=Bound pvc/data-web-stateful-0 pvc/data-web-stateful-1 --timeout=120s

echo ""
echo "--- Headless Service, StatefulSet Pods & Per-Pod PVCs ---"
kubectl get svc web-headless -o wide
kubectl get statefulset web-stateful -o wide
kubectl get pods -l app=stateful-demo -o wide
kubectl get pvc -l app=stateful-demo

echo ""
echo "--- Per-Pod DNS Resolution & Identity Check via Headless Service ---"
kubectl run dns-state-tester --rm -i --restart=Never --image=busybox:1.36 -- \
  sh -c "nslookup web-stateful-0.web-headless.default.svc.cluster.local && \
         nslookup web-stateful-1.web-headless.default.svc.cluster.local && \
         wget -qO- http://web-stateful-0.web-headless.default.svc.cluster.local && \
         wget -qO- http://web-stateful-1.web-headless.default.svc.cluster.local"

echo ""
echo "--- Deleting web-stateful-0 to Verify Ordinal Identity & PVC Retention ---"
kubectl delete pod web-stateful-0
kubectl rollout status statefulset/web-stateful --timeout=150s
kubectl get pods -l app=stateful-demo -o wide
kubectl get pvc -l app=stateful-demo

echo ""
echo "SUCCESS: StatefulSet ordinal pods, headless DNS records, and per-pod PVCs verified!"
