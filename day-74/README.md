# Day 74: Capstone Part 1 – Full CI Pipeline (Lint + Build + Security Scan + SBOM)

## Overview
Capstone Part 1 unifies container linting, secret detection, hardened image building, vulnerability scanning, and SBOM generation into a repeatable Jenkins Declarative CI pipeline (`day-74/Jenkinsfile`)[cite: 20].

## Pipeline Stages
1. **Lint (Hadolint + Gitleaks):** Validates Dockerfile best practices and scans for exposed secrets.
2. **Build Hardened Image:** Builds a multi-stage, non-root (`UID 10001`) Python container with `HEALTHCHECK`.
3. **Security Scan (Trivy):** Audits container dependencies for `HIGH` and `CRITICAL` vulnerabilities.
4. **SBOM & Pipeline Validation:** Generates CycloneDX and SPDX SBOM artifacts and validates non-empty artifact generation.
