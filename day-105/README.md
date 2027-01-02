# Day 105: Data Sources, count, for_each & Dynamic Blocks

## Overview
Implemented repeatable Terraform resource patterns using `count`, `for_each`, dynamic rule rendering, and a read-only `data` source (`day-105/verify-meta-args.sh`).

## Key Concepts Covered
- **`count` Meta-Argument:** Provisioned indexed worker configuration files (`worker-0.conf`, `worker-1.conf`).
- **`for_each` Meta-Argument:** Created keyed service manifests from a structured map (`frontend`, `api`, `metrics`).
- **Dynamic Rule Composition & Data Sources:** Built a policy JSON document from structured rule objects and verified its SHA-256 via `data.local_file`.
