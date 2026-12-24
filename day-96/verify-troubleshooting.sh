#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 96: Troubleshooting – CrashLoopBackOff, ImagePullBackOff, DNS & Networking ==="

docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 30); do
  if kubectl get nodes >/dev/null 2>&1; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done

NS="day96-troubleshoot"
kubectl delete ns "${NS}" --ignore-not-found=true >/dev/null 2>&1 || true
kubectl create ns "${NS}"

echo ""
echo "--- Phase 1: Reproducing ImagePullBackOff, CrashLoopBackOff & Service Selector Bug ---"
kubectl apply -f day-96/broken/broken-workloads.yaml
sleep 12

echo ""
echo "[Broken State] Pods & Endpoints:"
kubectl get pods,ep -n "${NS}"

CRASH_POD=$(kubectl get pods -n "${NS}" -l app=crashloop-app -o jsonpath='{.items[0].metadata.name}')
echo ""
echo "[Diagnostics] CrashLoopBackOff Container Logs:"
kubectl logs -n "${NS}" "${CRASH_POD}" 2>/dev/null || true

echo ""
echo "--- Phase 2: Applying Fixed Manifests & Verifying Recovery ---"
kubectl apply -f day-96/fixed/fixed-workloads.yaml

kubectl rollout status deployment/broken-image-app -n "${NS}" --timeout=120s
kubectl rollout status deployment/crashloop-app -n "${NS}" --timeout=120s
kubectl rollout status deployment/backend-api -n "${NS}" --timeout=120s

echo ""
echo "[Recovered State] Pods & Endpoints:"
kubectl get pods,ep -n "${NS}" -o wide

echo ""
echo "[DNS & HTTP Check] Verifying CoreDNS Resolution & Service Connectivity:"
CHECK_POD=$(kubectl get pods -n "${NS}" -l app=crashloop-app -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n "${NS}" "${CHECK_POD}" -- nslookup backend-api-svc.day96-troubleshoot.svc.cluster.local
HTTP_STATUS=$(kubectl exec -n "${NS}" "${CHECK_POD}" -- wget -S --spider http://backend-api-svc.day96-troubleshoot.svc.cluster.local 2>&1 | grep "HTTP/" | awk '{print $2}')
echo "Service DNS HTTP Status: ${HTTP_STATUS}"
[ "${HTTP_STATUS}" = "200" ]

echo ""
echo "SUCCESS: Reproduced, diagnosed, and resolved ImagePullBackOff, CrashLoopBackOff, and DNS/Service networking!"
