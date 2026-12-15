#!/bin/bash
set -euo pipefail

NGINX_CONFIG="/etc/nginx/sites-available/bluegreen"

echo "Starting Blue-Green deployment..."

if grep -q "server 127.0.0.1:5000;" "$NGINX_CONFIG"; then
    ENVIRONMENT="green"
    PORT=5001
    CONTAINER="green-container"
    IMAGE="bluegreen-app:green"
    SWITCH_SCRIPT="/usr/local/sbin/switch-to-green"
else
    ENVIRONMENT="blue"
    PORT=5000
    CONTAINER="bluegreen-container"
    IMAGE="bluegreen-app:blue"
    SWITCH_SCRIPT="/usr/local/sbin/switch-to-blue"
fi

echo "Deploying to $ENVIRONMENT environment..."

docker rm -f "$CONTAINER" 2>/dev/null || true

if ! docker run -d \
    --name "$CONTAINER" \
    --restart unless-stopped \
    -p "$PORT:5000" \
    "$IMAGE"; then
    echo "Deployment failed. Existing active traffic remains unchanged."
    exit 1
fi

echo "Checking application health..."

HEALTHY=false

for i in {1..30}; do
    if curl -fsS "http://localhost:$PORT/health"; then
        HEALTHY=true
        echo "Health check successful!"
        break
    fi
    sleep 2
done

if [ "$HEALTHY" != "true" ]; then
    echo "Deployment failed. Removing unhealthy container."
    docker rm -f "$CONTAINER" || true
    echo "Rollback protection: previous active traffic remains unchanged."
    exit 1
fi

echo "Switching Nginx traffic..."

if ! sudo "$SWITCH_SCRIPT"; then
    echo "Traffic switch failed. Removing new deployment."
    docker rm -f "$CONTAINER" || true
    echo "Previous active traffic should remain unchanged."
    exit 1
fi

echo "Blue-Green deployment completed successfully!"
