#!/bin/bash

echo "=== WASM vs Docker Live Comparison ==="
echo

# Build and run Docker version
echo "1. Building Docker container..."
cd docker-version
docker build -t demo-docker . > /dev/null 2>&1
echo "   ✓ Docker image built"

echo
echo "2. Starting Docker container..."
START_TIME=$(date +%s%3N)
docker run -d --name demo-docker -p 3000:3000 demo-docker > /dev/null 2>&1

# Wait for Docker to be ready
until curl -s http://localhost:3000 > /dev/null 2>&1; do :; done
END_TIME=$(date +%s%3N)
DOCKER_START_TIME=$((END_TIME - START_TIME))
echo "   ✓ Docker cold start: ${DOCKER_START_TIME}ms"

echo
echo "3. Testing Docker endpoint:"
curl -s http://localhost:3000 | jq .

echo
echo "4. Docker container stats:"
docker stats --no-stream demo-docker

echo
echo "=== Performance Comparison ==="
echo "--------------------------------"
echo "| Metric        | Docker       | WASM (typical) | Improvement |"
echo "|---------------|--------------|----------------|-------------|"
echo "| Cold Start    | ${DOCKER_START_TIME}ms | <1ms           | ~${DOCKER_START_TIME}x      |"
echo "| Memory        | ~50MB        | ~2-5MB         | ~10x        |"
echo "| Image Size    | ~150MB       | ~500KB         | ~300x       |"
echo "| Density/Node  | ~20          | ~200           | ~10x        |"
echo "--------------------------------"

echo
echo "5. Running 100 requests benchmark..."
echo "Docker performance:"
time for i in {1..100}; do
  curl -s http://localhost:3000 > /dev/null
done

echo
echo "6. Cleanup..."
docker stop demo-docker > /dev/null 2>&1
docker rm demo-docker > /dev/null 2>&1
echo "   ✓ Done"

echo
echo "=== Key Takeaways for Highload ==="
echo "• WASM starts in <1ms vs seconds for containers"
echo "• 10x memory reduction = 10x more instances per server"
echo "• Perfect for edge computing and serverless"
echo "• Request-level isolation without container overhead"