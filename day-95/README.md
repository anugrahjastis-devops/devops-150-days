# Day 95: Kustomize – Base & Overlays

## Overview
Implemented a template-free Kubernetes configuration workflow using Kustomize (`day-95/base` and `day-95/overlays/{dev,prod}`) and verified multi-environment deployments in `day95-kustomize-dev` and `day95-kustomize-prod` (`day-95/verify-kustomize.sh`).

## Key Concepts Covered
- **Base & Overlays Architecture:** Sharing clean Kubernetes YAML manifests in `base/` while isolating environment mutations in `overlays/dev` and `overlays/prod`.
- **Built-in Transformers & Generators:** Using `namespace`, `namePrefix`, `replicas`, strategic merge `patches`, and hashed `configMapGenerator` without templating syntax.
- **Native `kubectl` Integration:** Rendering manifests via `kubectl kustomize` and deploying directly with `kubectl apply -k`.
