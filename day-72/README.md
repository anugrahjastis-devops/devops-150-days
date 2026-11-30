# Day 72: Docker Buildx, Multi-Architecture Builds (`amd64`, `arm64`), Image Tagging

## Objective
Build and publish multi-architecture container images supporting both `linux/amd64` and `linux/arm64` platforms using **Docker Buildx** and **QEMU (`binfmt`)**, implementing structured image tagging (`v1.0.<BUILD_NUMBER>`, `sha-<commit>`, and `latest`) in a Jenkins Declarative Pipeline.

## Architecture & Workflow
1. **Tag Metadata Extraction:** Derives semantic build tag (`v1.0.<BUILD_NUMBER>`), immutable Git commit tag (`sha-<short_sha>`), and floating `latest` tag.
2. **QEMU & Buildx Driver Bootstrap:** Registers cross-architecture binary emulation (`tonistiigi/binfmt`) and initializes a `docker-container` Buildx builder (`multiarch-builder`).
3. **Multi-Platform Build & Registry Push:** Uses `docker buildx build --platform linux/amd64,linux/arm64 --push` with automatic `TARGETARCH` / `TARGETPLATFORM` build args and non-root runtime hardening.
4. **Manifest List Verification:** Inspects the pushed multi-arch manifest list via `docker buildx imagetools inspect` to verify digests for both `amd64` and `arm64`.

## Files Included
- `Dockerfile`: Multi-stage, non-root Dockerfile with `TARGETARCH` / `TARGETPLATFORM` args and OCI labels.
- `.dockerignore`: Minimal build context configuration.
- `app.py` & `requirements.txt`: Python Flask + Gunicorn microservice reporting CPU architecture (`platform.machine()`).
- `Jenkinsfile`: Declarative CI pipeline automating Buildx setup, multi-arch push, and manifest inspection.
