# Day 71: Dockerfile Best Practices, Hadolint, Multi-Stage Builds & Non-root Users (+ Jenkins CD Rollback)

## Objective
Implement production-grade container hardening by linting a `Dockerfile` with **Hadolint**, separating build and runtime dependencies using **Multi-Stage Builds**, minimizing build context with `.dockerignore`, adding a native `HEALTHCHECK`, and running the container as a **non-root user (`appuser`, UID `10001`)** — paired with a parameterized Jenkins Continuous Deployment & auto-rollback pipeline.

## Architecture & Key Practices
1. **Hadolint Static Analysis:** Enforces Dockerfile best practices (pinned versions, clean layers, zero lint warnings).
2. **Multi-Stage Build (`builder` -> `runtime`):** Compiles Python dependencies into `/opt/venv` in the builder stage and copies only the clean virtual environment to the slim runtime image.
3. **Least-Privilege Non-Root Execution:** Creates `appuser` (`UID 10001`) and drops root privileges via `USER appuser` before running Gunicorn.
4. **Automated CD & Rollback (`deploy.sh` & `Jenkinsfile`):** Deploys versioned images with live `/health` verification and automatic rollback to the previous working container on failure.

## Files Included
- `Dockerfile`: Two-stage hardened Dockerfile with non-root user (`UID 10001`) and native `HEALTHCHECK`.
- `.hadolint.yaml` & `.dockerignore`: Dockerfile linter rules and minimal build context exclusions.
- `app.py` & `requirements.txt`: Python Flask + Gunicorn API reporting runtime user and UID.
- `deploy.sh` & `Jenkinsfile`: Parameterized CD pipeline with health verification and auto-rollback.
