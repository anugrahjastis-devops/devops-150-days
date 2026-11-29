#!/usr/bin/env bash
set -euo pipefail

IMAGE_REPO="${1:?Image repo required}"
TARGET_TAG="${2:?Target tag required}"
HOST_PORT="${3:-5050}"
CONTAINER_NAME="prod-devops-api"
FULL_IMAGE="${IMAGE_REPO}:${TARGET_TAG}"

echo "=== Day 71: Continuous Deployment Script ==="
echo "Target Image : ${FULL_IMAGE}"
echo "Target Port  : ${HOST_PORT}"

# Save previous running image for automatic rollback
PREV_IMAGE=""
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    PREV_IMAGE=$(docker inspect --format='{{.Config.Image}}' "${CONTAINER_NAME}" 2>/dev/null || true)
    echo "Previous Container Image: ${PREV_IMAGE:-none}"
fi

echo "[1/4] Pulling target image from Docker Hub..."
docker pull "${FULL_IMAGE}"

echo "[2/4] Stopping old container if running..."
docker rm -f "${CONTAINER_NAME}" >/dev/null 2>&1 || true

echo "[3/4] Starting new production container..."
docker run -d \
  --name "${CONTAINER_NAME}" \
  --restart unless-stopped \
  -p "${HOST_PORT}:5000" \
  -e APP_VERSION="${TARGET_TAG}" \
  "${FULL_IMAGE}"

sleep 3

echo "[4/4] Running live HTTP health & endpoint verification..."
if docker exec "${CONTAINER_NAME}" python -c "import urllib.request; r1=urllib.request.urlopen('http://localhost:5000/health').read().decode(); r2=urllib.request.urlopen('http://localhost:5000/').read().decode(); print('HEALTH:', r1); print('ROOT:', r2)"; then
    echo "DEPLOYMENT SUCCESSFUL: ${FULL_IMAGE} is live on port ${HOST_PORT}!"
else
    echo "DEPLOYMENT FAILED! Initiating automatic rollback..."
    docker rm -f "${CONTAINER_NAME}" >/dev/null 2>&1 || true
    if [ -n "${PREV_IMAGE}" ]; then
        docker run -d \
          --name "${CONTAINER_NAME}" \
          --restart unless-stopped \
          -p "${HOST_PORT}:5000" \
          -e APP_VERSION="rollback-restored" \
          "${PREV_IMAGE}"
        echo "ROLLBACK COMPLETE: Restored ${PREV_IMAGE}"
    fi
    exit 1
fi
