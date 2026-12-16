#!/usr/bin/env bash
set -euo pipefail

echo "=== Day 88: Namespaces, RBAC, Roles, ClusterRoles & ServiceAccounts ==="

# Ensure kind cluster is running if stopped
docker start devops-day76-control-plane devops-day76-worker >/dev/null 2>&1 || true
kubectl cluster-info --request-timeout=15s >/dev/null

kubectl apply -f day-88/rbac-demo.yaml
kubectl wait -n day88-rbac --for=condition=Ready pod/day88-rbac-pod --timeout=90s

echo ""
echo "--- ServiceAccounts, Roles & Bindings in day88-rbac ---"
kubectl get sa,role,rolebinding -n day88-rbac
kubectl get clusterrole day88-node-ns-reader
kubectl get clusterrolebinding day88-bind-cluster-auditor

echo ""
echo "--- Verifying Namespace-Scoped RBAC (day88-viewer-sa) ---"
VIEWER_SA="system:serviceaccount:day88-rbac:day88-viewer-sa"
echo "1. list pods in day88-rbac (Expected: yes)   -> $(kubectl auth can-i list pods -n day88-rbac --as="$VIEWER_SA" || true)"
echo "2. delete pods in day88-rbac (Expected: no)  -> $(kubectl auth can-i delete pods -n day88-rbac --as="$VIEWER_SA" || true)"
echo "3. list secrets in day88-rbac (Expected: no) -> $(kubectl auth can-i list secrets -n day88-rbac --as="$VIEWER_SA" || true)"
echo "4. list pods in default ns (Expected: no)    -> $(kubectl auth can-i list pods -n default --as="$VIEWER_SA" || true)"

echo ""
echo "--- Verifying Cluster-Scoped RBAC (day88-cluster-auditor-sa) ---"
AUDITOR_SA="system:serviceaccount:day88-rbac:day88-cluster-auditor-sa"
echo "1. list nodes cluster-wide (Expected: yes)   -> $(kubectl auth can-i list nodes --as="$AUDITOR_SA" || true)"
echo "2. list namespaces (Expected: yes)           -> $(kubectl auth can-i list namespaces --as="$AUDITOR_SA" || true)"
echo "3. delete nodes (Expected: no)               -> $(kubectl auth can-i delete nodes --as="$AUDITOR_SA" || true)"

# Assert exact expected RBAC decisions
[ "$(kubectl auth can-i list pods -n day88-rbac --as="$VIEWER_SA")" = "yes" ]
[ "$(kubectl auth can-i delete pods -n day88-rbac --as="$VIEWER_SA" || true)" = "no" ]
[ "$(kubectl auth can-i list pods -n default --as="$VIEWER_SA" || true)" = "no" ]
[ "$(kubectl auth can-i list nodes --as="$AUDITOR_SA")" = "yes" ]
[ "$(kubectl auth can-i delete nodes --as="$AUDITOR_SA" || true)" = "no" ]

echo ""
echo "SUCCESS: Namespace isolation, ServiceAccounts, Role/RoleBinding, and ClusterRole/ClusterRoleBinding verified!"
