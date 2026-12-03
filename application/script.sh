#!/bin/bash
# Build Docker images and load them into the local K3s cluster
# Usage: ./script.sh [with-newrelic|without-newrelic]
# Set PUSH=true to push to Docker Hub instead (requires docker login as DOCKER_USER)

set -euo pipefail

DOCKER_USER="${DOCKER_USER:-huypvn98}"
PUSH="${PUSH:-false}"

# Accepts 'with-newrelic' or 'without-newrelic' as the first argument
MODE="${1:-without-newrelic}"

if [[ "$MODE" == "with-newrelic" ]]; then
  DOCKERFILE_NAME="Dockerfile-with-NewRelic"
  TAG="withnewrelic"
else
  DOCKERFILE_NAME="Dockerfile"
  TAG="withoutnewrelic"
fi

services=(
  "dotnet"
  "react-crud-app"
  "python"
)

for service in "${services[@]}"; do
  image="$DOCKER_USER/$service:$TAG"

  echo "=== Building $image using $DOCKERFILE_NAME ==="
  docker build -t "$image" -f "$service/$DOCKERFILE_NAME" "$service"

  if [[ "$PUSH" == "true" ]]; then
    echo "=== Pushing $image ==="
    docker push "$image"
  else
    echo "=== Importing $image into K3s ==="
    docker save "$image" | sudo k3s ctr images import -
  fi
done

echo "✅ All images built successfully!"
