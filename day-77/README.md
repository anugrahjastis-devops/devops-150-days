# Day 77: Pods, Labels, Selectors & Multi-Container Patterns (Sidecar, Init Containers)

## Overview
Implemented a Kubernetes Pod (`order-service-pod`) demonstrating labels, label selectors, an `initContainer` for pre-start setup, a main application container writing logs to a shared `emptyDir` volume, and a `log-sidecar` container streaming those logs.

## Key Concepts Covered
- **Pod Lifecycle & Multi-Container Design:** Shared network and `emptyDir` volume across `initContainers` and `containers`.
- **Labels & Selectors:** Tagging Pods with `app`, `tier`, and `day` labels and querying with equality/set-based selectors (`-l`).
- **Init & Sidecar Containers:** Running `init-setup` before startup and streaming logs concurrently via `log-sidecar`.
