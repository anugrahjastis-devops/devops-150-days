# Day 76: Kubernetes Architecture, Control Plane, Worker Nodes, kind & kubectl

## Overview
Started Phase 2 (Kubernetes Fundamentals to Production) by setting up `kubectl` and `kind` (Kubernetes in Docker), provisioning a multi-node local cluster (`devops-day76`) with a control-plane and worker node, and inspecting cluster components.

## Key Components Verified
- **Control Plane:** `kube-apiserver`, `etcd`, `kube-scheduler`, `kube-controller-manager`
- **Worker Node & Networking:** `kubelet`, `kube-proxy`, CoreDNS (`kube-system`)
- **CLI & Cluster Tooling:** `kubectl` and `kind`
