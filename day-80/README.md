# Day 80: Kubernetes Services – ClusterIP, NodePort & LoadBalancer

## Overview
Exposed the `web-app` Deployment using three Kubernetes Service types (`ClusterIP`, `NodePort`, and `LoadBalancer`), verified `Endpoints` mapping to Pod IPs, tested internal CoreDNS resolution and HTTP routing via `ClusterIP`, and confirmed external node-level traffic on `NodePort` `30080`.

## Key Concepts Covered
- **ClusterIP:** Stable internal virtual IP and CoreDNS service discovery (`web-app-clusterip.default.svc.cluster.local`).
- **NodePort:** Exposing services across cluster nodes on static port `30080`.
- **LoadBalancer:** Declarative external load-balancer service specification and endpoint routing.
