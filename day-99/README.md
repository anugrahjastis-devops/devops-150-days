# Day 99: Capstone – Multi-Tier Application (Frontend + API + DB) on Kubernetes

## Overview
Architected, deployed, and verified a production-style 3-tier application (`Frontend` -> `Backend API` -> `PostgreSQL Database`) in namespace `day99-capstone` (`day-99/verify-capstone-multitier.sh`).

## Key Concepts Covered
- **Tier 3 — Stateful PostgreSQL Database:** Deployed `postgres-db` `StatefulSet` with dynamic `PersistentVolumeClaim` (`volumeClaimTemplates`) and `Secret`-injected credentials.
- **Tier 2 — Scalable Python Backend API:** Deployed 2 replicas of `backend-api` with readiness/liveness probes querying PostgreSQL over internal CoreDNS (`postgres-svc.day99-capstone.svc.cluster.local`).
- **Tier 1 — Nginx Frontend Reverse Proxy:** Deployed 2 replicas of `frontend-web` routing `/` to the web tier and proxying `/api/` traffic to `backend-api-svc`.
- **Zero-Trust Network Isolation:** Enforced `NetworkPolicy` (`restrict-db-ingress`) permitting port `5432` access exclusively from `backend-api` pods while blocking direct `frontend-web` -> DB access.
