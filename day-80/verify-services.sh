#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 80: Kubernetes Services (ClusterIP, NodePort & LoadBalancer) ==="
kubectl apply -f day-80/services-web.yaml

echo ""
echo "--- Services Overview ---"
kubectl get svc -l app=web-app -o wide

echo ""
echo "--- Service Endpoints (Mapped Pod IPs) ---"
kubectl get endpoints -l app=web-app

echo ""
echo "--- In-Cluster DNS & HTTP Test via ClusterIP ---"
kubectl run svc-tester --rm -i --restart=Never --image=busybox:1.36 -- \
  sh -c "nslookup web-app-clusterip.default.svc.cluster.local && wget -qO- http://web-app-clusterip | head -n 6"

echo ""
echo "--- NodePort (30080) Connectivity Check on Worker Node ---"
docker exec devops-day76-worker curl -s http://localhost:30080 | head -n 6
echo "SUCCESS: ClusterIP DNS/HTTP, NodePort (:30080), and LoadBalancer manifests verified!"
