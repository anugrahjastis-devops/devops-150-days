# Day 85: Liveness, Readiness & Startup Probes

## Overview
Configured a Kubernetes Pod (`day85-probes-pod`) with `startupProbe`, `readinessProbe`, and `livenessProbe` (`day-85/probes-demo.yaml`) and verified startup gating, readiness state transitions, and probe behavior (`day-85/verify-probes.sh`).

## Key Concepts Covered
- **Startup Probe:** Protects slow-starting containers from premature liveness/readiness failures during initialization.
- **Readiness Probe:** Controls whether a Pod is ready to receive `Service` traffic without unnecessarily restarting the container.
- **Liveness Probe:** Detects stuck/unhealthy containers and triggers container restarts when `failureThreshold` is reached.
