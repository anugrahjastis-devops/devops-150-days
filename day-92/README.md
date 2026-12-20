# Day 92: Helm Basics – Community Charts & Installation

## Overview
Installed Helm v3, configured the official Bitnami community chart repository, customized chart defaults via `day-92/nginx-values.yaml` (`replicaCount: 2`, `ClusterIP` service, resource requests/limits), and deployed and verified the `day92-nginx` release in namespace `day92-helm` (`day-92/verify-helm-basics.sh`).

## Key Concepts Covered
- **Helm Repositories & Search:** Adding and updating remote chart repositories (`helm repo add`, `helm repo update`, `helm search repo`).
- **Value Overrides (`-f values.yaml`):** Customizing replica counts, service types, labels, and resource bounds without modifying upstream chart templates.
- **Release Management:** Installing and inspecting Helm releases (`helm install`, `helm list`, `helm status`).
