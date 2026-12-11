#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 83: PersistentVolumes, PVCs & StorageClasses Verification ==="
kubectl delete pod day83-storage-pod --ignore-not-found=true
kubectl apply -f day-83/storage-demo.yaml

echo "--- Waiting for Pod & PVC Bound state ---"
kubectl wait --for=condition=Ready pod/day83-storage-pod --timeout=120s
kubectl wait --for=jsonpath='{.status.phase}'=Bound pvc/day83-data-pvc --timeout=120s

echo ""
echo "--- StorageClass, PVC & PV Status ---"
kubectl get storageclass day83-retain-sc
kubectl get pvc day83-data-pvc
kubectl get pv

echo ""
echo "--- Data Written Inside PVC ---"
kubectl exec day83-storage-pod -- cat /mnt/data/records.log

echo ""
echo "--- Recreating Pod to Verify Data Persistence Across Pod Lifecycle ---"
kubectl delete pod day83-storage-pod
kubectl apply -f day-83/storage-demo.yaml
kubectl wait --for=condition=Ready pod/day83-storage-pod --timeout=120s
kubectl exec day83-storage-pod -- cat /mnt/data/records.log

echo ""
echo "SUCCESS: StorageClass, PVC/PV binding, and persistent data across Pod recreation verified!"
