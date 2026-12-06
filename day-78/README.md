# Day 78: ReplicaSets & Deployments – Declarative Manifests & Scaling

## Overview
Created a declarative Kubernetes `Deployment` (`web-app-deployment`) managing `nginx:1.27-alpine` Pods through a `ReplicaSet`, practiced horizontal scaling (`kubectl scale`), and verified ReplicaSet self-healing when a Pod is deleted.

## Key Concepts Covered
- **Declarative Deployment Manifests:** Defining desired replica counts, label selectors, and Pod templates in YAML (`day-78/deployment-web.yaml`).
- **ReplicaSet Reconciliation:** Automatically maintaining desired Pod count and replacing terminated Pods.
- **Horizontal Scaling:** Scaling replicas up/down declaratively and via `kubectl scale`.
