#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 97: Kubernetes Internals – API Server, Scheduler, Controller Manager & etcd ==="

docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 45); do
  if [ "$(kubectl get --raw='/readyz' 2>/dev/null || true)" = "ok" ]; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done

echo ""
echo "--- Step 1: Control Plane Static Pods in kube-system ---"
kubectl get pods -n kube-system -l tier=control-plane -o wide

echo ""
echo "--- Step 2: Static Pod Manifests on Control Plane Node (/etc/kubernetes/manifests) ---"
docker exec devops-day76-control-plane ls -lh /etc/kubernetes/manifests/

echo ""
echo "--- Step 3: API Server Health & Readiness Probes (/readyz?verbose) ---"
kubectl get --raw='/readyz?verbose' | grep -E '\[(\+|\-)\](etcd|poststarthook/start-kube-apiserver|informer-sync|ping)' | head -n 10

echo ""
echo "--- Step 4: Inspecting etcd Keyspace & Cluster Health on Control Plane ---"
ETCD_POD=$(kubectl get pods -n kube-system -l component=etcd -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n kube-system "${ETCD_POD}" -- etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  endpoint health

kubectl exec -n kube-system "${ETCD_POD}" -- etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  get /registry/namespaces/ --prefix --keys-only | head -n 12

echo ""
echo "--- Step 5: Tracing Pod Creation Flow (API Server -> etcd -> Controller -> Scheduler -> Kubelet) ---"
NS="day97-internals"
kubectl delete ns "${NS}" --ignore-not-found=true >/dev/null 2>&1 || true
kubectl create ns "${NS}"
kubectl create deployment internals-demo --image=nginx:1.27-alpine --replicas=2 -n "${NS}"
kubectl rollout status deployment/internals-demo -n "${NS}" --timeout=120s

echo ""
echo "[Control Plane Events Trace]"
kubectl get events -n "${NS}" --sort-by='.lastTimestamp' -o custom-columns=REASON:.reason,SOURCE:.source.component,OBJECT:.involvedObject.name,MESSAGE:.message

echo ""
echo "[etcd Persisted Keys for day97-internals]"
kubectl exec -n kube-system "${ETCD_POD}" -- etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  get /registry/pods/day97-internals/ --prefix --keys-only

echo ""
echo "SUCCESS: Control plane components, static manifests, etcd state, and reconciliation events verified!"
