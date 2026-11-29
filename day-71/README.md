# Day 71: Jenkins CD Pipeline — Automated Container Deployment, Health Verification & Auto-Rollback

## Objective
Build a Continuous Deployment (CD) pipeline in Jenkins (`day-71/Jenkinsfile`) that pulls a versioned Docker image (`anugrahjastis/devops-150-days-api`) from Docker Hub, deploys it as a managed container (`prod-devops-api`) on port `5050`, verifies live `/` and `/health` HTTP endpoints, and automatically rolls back to the previous working image if deployment or health verification fails.

## Architecture & Workflow
1. **Parameterized Release Selection:** Accepts `IMAGE_TAG` (default `v1.0.3` / `latest`) and `DEPLOY_PORT` (`5050`) at runtime.
2. **Pre-Deploy State Capture:** Inspects existing `prod-devops-api` container to record the last known good image tag before replacement.
3. **Authenticated Registry Pull:** Uses Jenkins `withCredentials` (`dockerhub-creds`) to pull the target image securely.
4. **Live Smoke Verification & Auto-Rollback:** Validates live JSON endpoints (`/health` and `/`); automatically restores the previous container version if checks fail.

## Files Included
- `deploy.sh`: Idempotent container deployment script with state capture, health verification, and automatic rollback.
- `Jenkinsfile`: Parameterized Declarative CD pipeline orchestrating pull, deployment, verification, and status reporting.
