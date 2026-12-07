# Day 79: Rolling Updates, Rollbacks & Deployment Strategies

## Overview
Configured a Kubernetes `Deployment` (`web-app-deployment`) with a zero-downtime `RollingUpdate` strategy (`maxSurge: 1`, `maxUnavailable: 0`), performed a rolling image upgrade (`nginx:1.27-alpine` -> `nginx:1.27.2-alpine`), inspected ReplicaSet revisions, and executed a `kubectl rollout undo` rollback.

## Key Concepts Covered
- **RollingUpdate Tuning:** Controlling rollout pace and availability with `maxSurge` and `maxUnavailable`.
- **Rollout History & Rollbacks:** Tracking revisions via ReplicaSets and `kubernetes.io/change-cause`, then reverting cleanly with `kubectl rollout undo`.
- **Deployment Strategies Overview:** Comparing `RollingUpdate`, `Recreate`, Blue-Green, and Canary release patterns.
