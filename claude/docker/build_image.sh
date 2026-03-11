#!/bin/bash

# Build script for Claude Vide Coding Docker image
# Usage: ./build.sh

set -e  # Exit on error

# Configuration
IMAGE_NAME="claude-yolo"
IMAGE_TAG="latest"
DOCKER_BUILDKIT=1

echo "========================================"
echo "Building Claude Vide Coding Docker Image"
echo "========================================"
echo "Image: ${IMAGE_NAME}:${IMAGE_TAG}"
echo "BuildKit: ${DOCKER_BUILDKIT}"
echo "========================================"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker and try again."
    exit 1
fi

# Build the image
echo "Building image..."
DOCKER_BUILDKIT=${DOCKER_BUILDKIT} docker build -f Dockerfile \
    -t "${IMAGE_NAME}:${IMAGE_TAG}" \
    .

echo ""
echo "========================================"
echo "Build completed successfully!"
echo "========================================"
echo "Image: ${IMAGE_NAME}:${IMAGE_TAG}"
echo ""
echo "To run the container:"
echo "  docker run -it ${IMAGE_NAME}:${IMAGE_TAG}"
echo ""
echo "To view the image:"
echo "  docker images | grep ${IMAGE_NAME}"
echo "========================================"