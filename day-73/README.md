# Day 73: Trivy, Gitleaks, SBOM, Image Signing & Build Provenance

## Objective
Implement end-to-end container supply chain security in Jenkins (`day-73/Jenkinsfile`) combining **Gitleaks** secret detection, **Trivy** vulnerability scanning, **CycloneDX & SPDX SBOM** generation, **Sigstore Cosign** cryptographic image signing, and **SLSA Build Provenance** attestation.

## Security Pipeline Stages
1. **Gitleaks Secret Scan:** Scans repository files against custom `.gitleaks.toml` rules to block hardcoded secrets or credentials.
2. **Hardened Container Build:** Builds a multi-stage, non-root (`UID 10001`) Python microservice image.
3. **Trivy CVE Scanning:** Audits container OS and Python dependencies for `HIGH` and `CRITICAL` vulnerabilities.
4. **SBOM Generation:** Produces machine-readable Software Bills of Materials in both **CycloneDX** (`sbom.cdx.json`) and **SPDX** (`sbom.spdx.json`) formats.
5. **Cosign Image Signing & SLSA Provenance:** Signs the immutable `@sha256` registry digest with Cosign, verifies the signature, and attaches a signed SLSA provenance attestation.

## Files Included
- `Dockerfile`, `app.py`, `requirements.txt`, `.dockerignore`: Hardened non-root Flask + Gunicorn service.
- `.gitleaks.toml`: Secret scanning configuration.
- `Jenkinsfile`: 6-stage DevSecOps supply chain security pipeline.
