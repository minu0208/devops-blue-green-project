#!/bin/bash
set -e

NGINX_CONFIG="/etc/nginx/sites-available/bluegreen"

echo "Starting Blue-Green deployment..."

if grep -q "127.0.0.1:5000" "$NGINX_CONFIG"; then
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

docker run -d \
    --name "$CONTAINER" \
    --restart unless-stopped \
    -p "$PORT:5000" \
    "$IMAGE"

echo "Checking application health..."

for i in {1..30}; do
    if curl -fsS "http://localhost:$PORT/health"; then
        echo "Health check successful!"
        break
    fi

    if [ "$i" -eq 30 ]; then
        echo "Deployment failed: health check unsuccessful"
        docker rm -f "$CONTAINER"
        exit 1
    fi

    sleep 2
done

echo "Switching Nginx traffic..."

sudo "$SWITCH_SCRIPT"

echo "Blue-Green deployment completed!"
