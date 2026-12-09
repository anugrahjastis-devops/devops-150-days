# Day 81: Ingress Controller, Host/Path Routing, TLS & cert-manager

## Overview
Deployed an `ingress-nginx` controller and `cert-manager` on the local `kind` cluster, provisioned a TLS `Certificate` and `Secret` via a `ClusterIssuer`, and configured host- and path-based routing (`app.local.dev` with `/` and `/api` paths) with HTTPS TLS termination (`day-81/ingress-tls.yaml`).

## Key Concepts Covered
- **Ingress Controller (`ingress-nginx`):** Handles external HTTP/HTTPS entry and applies Kubernetes `Ingress` routing rules.
- **Host & Path Routing:** Routes `app.local.dev/` to `web-app-clusterip` and `app.local.dev/api` to `api-echo-clusterip`.
- **TLS & `cert-manager`:** Automates certificate issuance into a Kubernetes TLS `Secret` (`day81-app-tls-secret`) and attaches it to `Ingress.spec.tls`.
