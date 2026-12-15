# Day 87: HPA, Metrics Server & Autoscaling Load Tests

## Overview
Installed and configured `metrics-server` with `kind`-compatible kubelet flags, deployed a CPU-requested application (`day87-cpu-app`) with a `HorizontalPodAutoscaler` (`day87-cpu-hpa`, target `40%` CPU utilization, `1`–`5` replicas) (`day-87/hpa-load-demo.yaml`), and ran a load test to observe autoscaling behavior (`day-87/verify-hpa.sh`).

## Key Concepts Covered
- **Metrics Server:** Aggregating real-time container CPU and memory metrics for `kubectl top` and HPA.
- **HorizontalPodAutoscaler (`autoscaling/v2`):** Scaling replicas dynamically based on target CPU utilization, `minReplicas`/`maxReplicas`, and scaling behavior policies.
- **Load Testing & Requests:** Ensuring CPU requests are defined so HPA can compute utilization percentages accurately under load.
