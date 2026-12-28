# Day 100: Capstone – Helm, Ingress, Autoscaling, Probes, RBAC & Architecture Review

## Overview
Packaged and verified the Phase 2 finale Helm chart (`day-100/chart/capstone-platform`) combining least-privilege RBAC, startup/readiness/liveness probes, `HorizontalPodAutoscaler`, path-based `Ingress`, and an architecture review (`day-100/verify-capstone-100.sh`).

## Key Concepts Covered
- **Helm Packaging & Lifecycle:** `helm lint`, `helm template`, and `helm upgrade --install --wait` in `day100-capstone`.
- **Least-Privilege RBAC & Runtime Hardening:** Dedicated `ServiceAccount` (`automountServiceAccountToken: false`), scoped `Role`/`RoleBinding`, and `seccompProfile: RuntimeDefault`.
- **Resilience & Autoscaling:** `startupProbe`, `readinessProbe`, `livenessProbe`, resource bounds, and `autoscaling/v2` `HorizontalPodAutoscaler`.
- **Ingress Routing & Review:** Host/path `Ingress` (`capstone.local`) plus blast-radius and rollout-safety review.
