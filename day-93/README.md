# Day 93: Custom Helm Charts – `Chart.yaml`, `values.yaml` & Templates

## Overview
Built a complete custom Helm chart (`day-93/webapp-chart`) from scratch with `Chart.yaml`, `values.yaml`, `_helpers.tpl`, `configmap.yaml`, `deployment.yaml`, and `service.yaml`, then linted, rendered, installed, and verified the `day93-app` release in namespace `day93-custom-helm` (`day-93/verify-custom-chart.sh`).

## Key Concepts Covered
- **Chart Structure (`Chart.yaml` & `values.yaml`):** Separating chart metadata from environment-configurable parameters.
- **Go Templating & `_helpers.tpl`:** Using named templates (`define` / `include`), `nindent`, and `toYaml` for clean, DRY manifests.
- **Chart Validation & Deployment:** Running `helm lint`, `helm template`, and `helm install` with live HTTP verification of mounted ConfigMap content.
