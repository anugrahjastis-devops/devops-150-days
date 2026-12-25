# Day 97: Kubernetes Internals – API Server, Scheduler, Controller Manager & `etcd`

## Overview
Inspected the live Kubernetes control plane architecture on `devops-day76-control-plane` and traced the end-to-end Pod reconciliation pipeline across `kube-apiserver`, `etcd`, `kube-controller-manager`, `kube-scheduler`, and `kubelet` (`day-97/verify-k8s-internals.sh`).

## Key Concepts Covered
- **Control Plane Static Pods:** Verified `etcd`, `kube-apiserver`, `kube-controller-manager`, and `kube-scheduler` running from `/etc/kubernetes/manifests/`.
- **`kube-apiserver` Readiness & `etcd` mTLS Inspection:** Queried `/readyz?verbose` and executed `etcdctl` (`endpoint health` and `/registry/...` keyspace inspection) using cluster PKI certificates.
- **Reconciliation Event Trace:** Observed `deployment-controller` -> `replicaset-controller` -> `default-scheduler` -> `kubelet` lifecycle events in `day97-internals`.
