#!/bin/bash
set -e

echo "========================================================="
echo " Shutting Down Patient Management Microservices"
echo "========================================================="

echo "1. Stopping all Docker Compose containers..."
docker compose down -v

echo "2. Cleaning up any lingering LocalStack ECS Tasks..."
# Find and remove any containers spawned natively by LocalStack for ECS tasks
ECS_TASKS=$(docker ps -aq --filter name=ls-ecs-)
if [ ! -z "$ECS_TASKS" ]; then
    docker rm -f $ECS_TASKS 2>/dev/null || true
    echo "Removed lingering ECS task containers."
else
    echo "No lingering ECS task containers found."
fi

echo "========================================================="
echo " Shutdown Complete!"
echo "========================================================="
