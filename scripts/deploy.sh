
#!/bin/bash
set -euo pipefail

NGINX_CONFIG="/etc/nginx/sites-available/bluegreen"

echo "Starting safe Blue-Green deployment..."

if grep -q "server 127.0.0.1:5000;" "$NGINX_CONFIG"; then
    ENVIRONMENT="green"
    PORT=5001
    TEMP_PORT=5005
    CONTAINER="green-container"
    IMAGE="bluegreen-app:green"
    SWITCH_SCRIPT="/usr/local/sbin/switch-to-green"
else
    ENVIRONMENT="blue"
    PORT=5000
    TEMP_PORT=5004
    CONTAINER="bluegreen-container"
    IMAGE="bluegreen-app:blue"
    SWITCH_SCRIPT="/usr/local/sbin/switch-to-blue"
fi

TEMP_CONTAINER="candidate-$ENVIRONMENT"
BACKUP_CONTAINER="backup-$CONTAINER"

echo "Preparing $ENVIRONMENT deployment..."

# Remove any stale temporary candidate.
docker rm -f "$TEMP_CONTAINER" 2>/dev/null || true

# Never delete an existing recovery backup.
if docker container inspect "$BACKUP_CONTAINER" >/dev/null 2>&1; then
    echo "ERROR: Backup container already exists."
    echo "Stopping deployment to protect the recovery backup."
    exit 1
fi

echo "Starting temporary candidate..."

docker run -d \
    --name "$TEMP_CONTAINER" \
    -p "$TEMP_PORT:5000" \
    "$IMAGE"

echo "Checking candidate health..."

HEALTHY=false

for i in {1..30}; do
    if curl -fsS "http://localhost:$TEMP_PORT/health" >/dev/null; then
        HEALTHY=true
        break
    fi
    sleep 2
done

if [ "$HEALTHY" != "true" ]; then
    echo "Candidate health check failed."
    docker rm -f "$TEMP_CONTAINER" || true
    exit 1
fi

echo "Candidate is healthy."

OLD_EXISTS=false

if docker container inspect "$CONTAINER" >/dev/null 2>&1; then
    OLD_EXISTS=true
    docker stop "$CONTAINER"
    docker rename "$CONTAINER" "$BACKUP_CONTAINER"
fi

docker rm -f "$TEMP_CONTAINER"

if ! docker run -d \
    --name "$CONTAINER" \
    --restart unless-stopped \
    -p "$PORT:5000" \
    "$IMAGE"; then

    echo "Deployment failed. Restoring previous container."

    if [ "$OLD_EXISTS" = "true" ]; then
        docker rename "$BACKUP_CONTAINER" "$CONTAINER"
        docker start "$CONTAINER"
    fi

    exit 1
fi

echo "Checking final deployment health..."

HEALTHY=false

for i in {1..30}; do
    if curl -fsS "http://localhost:$PORT/health" >/dev/null; then
        HEALTHY=true
        break
    fi
    sleep 2
done

if [ "$HEALTHY" != "true" ]; then
    echo "Final health check failed. Restoring previous container."

    docker rm -f "$CONTAINER" || true

    if [ "$OLD_EXISTS" = "true" ]; then
        docker rename "$BACKUP_CONTAINER" "$CONTAINER"
        docker start "$CONTAINER"
    fi

    exit 1
fi

echo "Final application is healthy."

echo "Switching Nginx traffic..."

if ! sudo "$SWITCH_SCRIPT"; then
    echo "Traffic switch failed. Restoring previous container."

    docker rm -f "$CONTAINER" || true

    if [ "$OLD_EXISTS" = "true" ]; then
        docker rename "$BACKUP_CONTAINER" "$CONTAINER"
        docker start "$CONTAINER"
    fi

    exit 1
fi

if [ "$OLD_EXISTS" = "true" ]; then
    docker rm -f "$BACKUP_CONTAINER"
fi

echo "Blue-Green deployment completed successfully!"

