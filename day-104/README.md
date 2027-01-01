# Day 104: Remote Backend, State Locking & State Security

## Overview
Configured a remote Terraform HTTP backend supporting atomic state persistence and concurrency locking, demonstrated state lock contention and recovery via `terraform force-unlock`, and enforced secret masking and restrictive file permissions (`day-104/verify-remote-backend.sh`).

## Key Concepts Covered
- **Remote Backend Storage:** Configured `backend "http"` to persist `remote-terraform.tfstate` centrally outside the working directory.
- **State Locking & Force-Unlock:** Simulated an active lock (`HTTP 423 Locked`), verified Terraform's lock conflict protection, and safely released the stale lock with `terraform force-unlock`.
- **State Security:** Masked secrets in CLI plans/outputs (`sensitive = true`) and enforced `0600` permissions via `local_sensitive_file`.
