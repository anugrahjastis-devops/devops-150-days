# Day 96: Troubleshooting – `CrashLoopBackOff`, `ImagePullBackOff`, DNS & Networking

## Overview
Reproduced, diagnosed, and resolved three core Kubernetes failure scenarios (`ImagePullBackOff`, `CrashLoopBackOff`, and `Service` selector / DNS routing mismatches) in namespace `day96-troubleshoot` (`day-96/verify-troubleshooting.sh`).

## Key Concepts Covered
- **`ImagePullBackOff` Diagnosis:** Inspecting pod events for invalid image tags (`nginx:nonexistent-tag-9999`) and remediating with verified tags (`nginx:1.27-alpine`).
- **`CrashLoopBackOff` Diagnosis:** Reading container exit logs (`kubectl logs`) for fatal startup errors and fixing container command execution.
- **DNS & Service Networking:** Diagnosing empty `Endpoints` caused by mismatched label selectors and verifying CoreDNS FQDN resolution (`backend-api-svc.day96-troubleshoot.svc.cluster.local`) with HTTP 200 checks.
