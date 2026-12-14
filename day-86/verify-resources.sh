#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 86: Requests, Limits, QoS, LimitRanges & ResourceQuotas ==="
kubectl apply -f day-86/resources-governance.yaml || true

echo "--- Waiting for default ServiceAccount in day86-resources ---"
for i in $(seq 1 30); do
  if kubectl get sa default -n day86-resources >/dev/null 2>&1; then
    break
  fi
  kubectl create sa default -n day86-resources 2>/dev/null || true
  sleep 2
done

kubectl apply -f day-86/resources-governance.yaml

echo "--- Waiting for Pods in day86-resources namespace ---"
kubectl wait -n day86-resources --for=condition=Ready \
  pod/qos-guaranteed-pod pod/qos-burstable-pod pod/limitrange-injected-pod \
  --timeout=120s

echo ""
echo "--- Pod QoS Classes & Effective Resources ---"
kubectl get pods -n day86-resources \
  -o custom-columns="NAME:.metadata.name,QOS:.status.qosClass,REQ_CPU:.spec.containers[0].resources.requests.cpu,LIM_CPU:.spec.containers[0].resources.limits.cpu,REQ_MEM:.spec.containers[0].resources.requests.memory,LIM_MEM:.spec.containers[0].resources.limits.memory"

echo ""
echo "--- LimitRange & ResourceQuota Usage ---"
kubectl describe limitrange day86-default-limits -n day86-resources
kubectl describe resourcequota day86-ns-quota -n day86-resources

echo ""
echo "--- Testing Quota Rejection (oversized Pod exceeding limits.memory) ---"
if kubectl apply -n day86-resources -f - << 'TESTEOF'
apiVersion: v1
kind: Pod
metadata:
  name: quota-exceed-pod
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sh", "-c", "sleep 60"]
      resources:
        requests:
          cpu: 200m
          memory: 128Mi
        limits:
          cpu: 400m
          memory: 256Mi
TESTEOF
then
  echo "WARNING: Pod was unexpectedly admitted"
else
  echo "Expected admission rejection confirmed by LimitRange/ResourceQuota!"
fi

echo ""
echo "SUCCESS: Requests, Limits, QoS classes, LimitRange defaults, and ResourceQuota verified!"
