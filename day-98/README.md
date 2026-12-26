# Day 98: CNI, CSI, CoreDNS, Cluster Upgrades, Node Maintenance & Backup/Restore

## Overview
Validated core cluster networking/storage subsystems (CNI, CoreDNS, CSI), executed safe node maintenance (`cordon`, `drain`, `uncordon`), inspected kubelet versions for upgrade readiness, and created a verified `etcd` disaster-recovery snapshot (`day-98/verify-cluster-ops.sh`).

## Key Concepts Covered
- **CNI, CoreDNS & CSI:** Verified `kindnet` CNI pods, `coredns` DNS resolution (`ops-web-svc.day98-ops.svc.cluster.local`), and dynamic `StorageClass` provisioning.
- **Node Maintenance Lifecycle:** Practiced `kubectl cordon`, `kubectl drain --ignore-daemonsets --delete-emptydir-data`, and `kubectl uncordon` on `devops-day76-worker`.
- **`etcd` Backup & Integrity Check:** Captured an atomic cluster snapshot via `etcdctl snapshot save` and validated revision/key integrity using `snapshot status`.
