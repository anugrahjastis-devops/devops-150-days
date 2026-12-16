# Day 88: Namespaces, RBAC, Roles, ClusterRoles & ServiceAccounts

## Overview
Configured namespace-scoped and cluster-scoped RBAC in `day88-rbac` using dedicated `ServiceAccount`s (`day88-viewer-sa` and `day88-cluster-auditor-sa`), a `Role` + `RoleBinding` (`pod-reader-role`), and a `ClusterRole` + `ClusterRoleBinding` (`day88-node-ns-reader`) (`day-88/rbac-demo.yaml`), and verified least-privilege access via `kubectl auth can-i` impersonation (`day-88/verify-rbac.sh`).

## Key Concepts Covered
- **ServiceAccounts:** Providing non-default workload identities to Pods (`serviceAccountName`).
- **Role & RoleBinding:** Granting read-only (`get`, `list`, `watch`) access on `pods` and `services` strictly within `day88-rbac`.
- **ClusterRole & ClusterRoleBinding:** Granting read-only visibility across cluster-scoped resources (`nodes`, `namespaces`) while denying mutations (`delete`).
