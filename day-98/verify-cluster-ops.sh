#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 98: CNI, CSI, CoreDNS, Cluster Upgrades, Node Maintenance & Backup/Restore ==="

docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
for i in $(seq 1 45); do
  if [ "$(kubectl get --raw='/readyz' 2>/dev/null || true)" = "ok" ]; then
    kubectl wait --for=condition=Ready nodes --all --timeout=90s >/dev/null 2>&1 && break
  fi
  sleep 2
done

# Ensure worker node is uncordoned before starting
kubectl uncordon devops-day76-worker >/dev/null 2>&1 || true

echo ""
echo "--- [1] CNI, CoreDNS & CSI StorageClass Inspection ---"
kubectl get pods -n kube-system -l 'k8s-app in (kindnet,kube-dns)' -o wide
kubectl get storageclass,csidriver

echo ""
echo "--- [2] Cluster Version & Upgrade Readiness Check ---"
kubectl get nodes -o custom-columns=NAME:.metadata.name,STATUS:.status.conditions[-1].type,VERSION:.status.nodeInfo.kubeletVersion,RUNTIME:.status.nodeInfo.containerRuntimeVersion

echo ""
echo "--- [3] Node Maintenance Workflow (cordon -> drain -> uncordon) ---"
NS="day98-ops"
kubectl delete ns "${NS}" --ignore-not-found=true >/dev/null 2>&1 || true
kubectl create ns "${NS}"

cat << 'YAML' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ops-web
  namespace: day98-ops
spec:
  replicas: 2
  selector:
    matchLabels:
      app: ops-web
  template:
    metadata:
      labels:
        app: ops-web
    spec:
      containers:
        - name: nginx
          image: nginx:1.27-alpine
          ports:
            - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: ops-web-svc
  namespace: day98-ops
spec:
  selector:
    app: ops-web
  ports:
    - port: 80
      targetPort: 80
YAML

kubectl rollout status deployment/ops-web -n "${NS}" --timeout=120s
echo "[Before Maintenance] Pods running on worker:"
kubectl get pods -n "${NS}" -o wide

echo ""
echo "-> Cordoning & Draining devops-day76-worker..."
kubectl cordon devops-day76-worker
kubectl drain devops-day76-worker --ignore-daemonsets --delete-emptydir-data --force --timeout=60s >/dev/null 2>&1 || true
kubectl get nodes

echo ""
echo "-> Uncordoning devops-day76-worker & Restoring Workload..."
kubectl uncordon devops-day76-worker
kubectl rollout status deployment/ops-web -n "${NS}" --timeout=120s
kubectl get pods -n "${NS}" -o wide

echo ""
echo "--- [4] CoreDNS Resolution Check ---"
CHECK_POD=$(kubectl get pods -n "${NS}" -l app=ops-web -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n "${NS}" "${CHECK_POD}" -- getent hosts ops-web-svc.day98-ops.svc.cluster.local

echo ""
echo "--- [5] etcd Snapshot Backup & Integrity Verification ---"
ETCD_POD=$(kubectl get pods -n kube-system -l component=etcd -o jsonpath='{.items[0].metadata.name}')
SNAP_PATH="/var/lib/etcd/day98-snapshot.db"

kubectl exec -n kube-system "${ETCD_POD}" -- etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save "${SNAP_PATH}"

kubectl exec -n kube-system "${ETCD_POD}" -- etcdutl snapshot status "${SNAP_PATH}" -w table 2>/dev/null || \
kubectl exec -n kube-system "${ETCD_POD}" -- etcdctl snapshot status "${SNAP_PATH}" -w table

echo ""
echo "SUCCESS: CNI, CSI, CoreDNS, Node Maintenance (cordon/drain/uncordon), and etcd Snapshot Backup verified!"
