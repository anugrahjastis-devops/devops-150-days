# Day 75: Capstone Part 2 – Multi-Arch Registry Push (GHCR) + Release Notes + Pipeline Validation

## Overview
Capstone Part 2 completes the end-to-end CI/CD delivery pipeline by building multi-architecture container images (`linux/amd64`, `linux/arm64`), pushing them to GitHub Container Registry (`ghcr.io`), generating structured release notes, and validating the remote multi-arch manifest list (`day-75/Jenkinsfile`).

## Pipeline Stages
1. **Lint & Secret Gate:** Runs Hadolint and Gitleaks before building release artifacts.
2. **Multi-Arch Build & Push to GHCR:** Uses Docker Buildx with QEMU emulation to build and push `linux/amd64` and `linux/arm64` images to `ghcr.io`.
3. **Generate Automated Release Notes:** Produces `RELEASE_NOTES.md` with image metadata, platforms, timestamp, and Git commit details.
4. **Pipeline & Multi-Arch Manifest Validation:** Inspects the live GHCR manifest list to verify both architectures exist alongside non-empty release notes.
