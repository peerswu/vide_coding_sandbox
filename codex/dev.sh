#!/bin/bash

# Service Management Script

set -e  # Exit on any error

# Configuration variables
PROJECT_NAME="project_name_placeholder"
NETWORK_NAME="${PROJECT_NAME}_network"
CONTAINER_NAME="${PROJECT_NAME}_workspace"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to display usage
usage() {
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo "  up        - Start service"
    echo "  down      - Stop and remove service"
    echo "  bash      - Run bash in the workspace container"
    echo "  logs      - View logs from the workspace container"
    echo "  status    - Show status of the workspace service"
    echo "  help      - Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 up"
    echo "  $0 bash"
    echo "  $0 logs"
}

# Function to start service
start_service() {
    echo -e "${GREEN}Starting service...${NC}"
    
    # Check if docker is running
    if ! docker info > /dev/null 2>&1; then
        echo -e "${RED}Error: Docker is not running. Please start Docker first.${NC}"
        exit 1
    fi
    
    # Check if the network exists
    if ! docker network ls | grep -q "${NETWORK_NAME}"; then
        echo -e "${YELLOW}Creating network ${NETWORK_NAME}...${NC}"
        docker network create ${NETWORK_NAME}
    fi
    
    # Build and start service using docker-compose
    echo -e "${GREEN}Building and starting service...${NC}"
    
    # Use docker-compose up to start service in detached mode
    docker-compose -f docker/docker-compose.yaml up -d
    
    # Wait a moment for the container to be ready
    sleep 2
    
    echo -e "${GREEN}Service started successfully.${NC}"
}

# Function to stop service
stop_service() {
    echo -e "${GREEN}Stopping service...${NC}"
    
    # Use docker-compose to stop service
    docker-compose -f docker/docker-compose.yaml down
    
    echo -e "${GREEN}Service stopped.${NC}"
}

# Function to run bash in container
run_bash() {
    echo -e "${GREEN}Running bash in container...${NC}"
    
    # Check if the container is running
    if ! docker ps | grep -q "${CONTAINER_NAME}"; then
        echo -e "${YELLOW}Container not running. Starting it first...${NC}"
        start_service
    fi
    
    # Run bash in the container
    docker exec -it ${CONTAINER_NAME} /bin/bash
}

# Function to view logs from container
view_logs() {
    echo -e "${GREEN}Viewing logs from container...${NC}"
    
    # Check if the container exists
    if ! docker ps -a | grep -q "${CONTAINER_NAME}"; then
        echo -e "${YELLOW}Container not found. Please start service first.${NC}"
        exit 1
    fi
    
    # View logs from the container
    docker logs ${CONTAINER_NAME}
}

# Function to check status of service
check_status() {
    echo -e "${GREEN}Checking status of service...${NC}"
    
    # Check if the container is running
    if docker ps | grep -q "${CONTAINER_NAME}"; then
        echo -e "${GREEN}✓ Service is running${NC}"
    else
        echo -e "${RED}✗ Service is not running${NC}"
    fi
    
    # Show container details if it exists
    docker ps -a | grep "${CONTAINER_NAME}" || echo "No container found"
}

# Function to run codex in container
run() {
    echo -e "${GREEN}Running codex in container...${NC}"
    
    # Check if the container is running
    if ! docker ps | grep -q "${CONTAINER_NAME}"; then
        echo -e "${YELLOW}Container not running. Starting it first...${NC}"
        start_service
    fi
    
    # Check if config file exists in container, if not copy from host
    if ! docker exec ${CONTAINER_NAME} test -f /home/developer/.codex/config.toml; then
        echo -e "${YELLOW}Config file not found in container. Copying from host...${NC}"
        # Copy config file from host to container
        docker cp ./docker/config.toml ${CONTAINER_NAME}:/home/developer/.codex/config.toml
    fi
    
    # Run codex in the container with specified model and flags
    # Include /home/developer/go/bin in PATH for go tools
    docker exec -it ${CONTAINER_NAME} /bin/bash -c 'export PATH=/home/developer/go/bin:$PATH; codex --profile lms -model "qwen/qwen3-coder-30b"'
}

# Main script logic
case "$1" in
    up)
        start_service
        ;;
    down)
        stop_service
        ;;
    start)
        start_service
        ;;
    stop)
        stop_service
        ;;
    bash)
        run_bash
        ;;
    logs)
        view_logs
        ;;
    status)
        check_status
        ;;
    run)
        run
        ;;
    help)
        usage
        ;;
    *)
        run
        ;;
esac

exit 0
