#!/bin/bash
set -e

echo "🚀 Building WASM for Docker WASM Runtime..."
echo "============================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Build parameters
WASM_IMAGE="wasm-server"
TRADITIONAL_IMAGE="wasm-wasmtime-server"

echo -e "${YELLOW}Step 1: Building WASM-only image...${NC}"
docker build --target wasm-only -t "${WASM_IMAGE}:wasm" .

echo -e "${YELLOW}Step 2: Building traditional image with Wasmtime...${NC}"
docker build --target runtime -t "${TRADITIONAL_IMAGE}:latest" .

echo -e "${YELLOW}Step 3: Verifying images...${NC}"
docker images | grep -E "(${WASM_IMAGE}|${TRADITIONAL_IMAGE})"

echo -e "${GREEN}✅ Build successful!${NC}"
echo ""
echo -e "${BLUE}To run with Docker WASM runtime:${NC}"
echo "  docker run --runtime=io.containerd.wasmedge.v1 --platform=wasi/wasm -p 8080:8080 ${WASM_IMAGE}:wasm"
echo ""
echo -e "${BLUE}To run with traditional runtime:${NC}"
echo "  docker run -p 8080:8080 ${TRADITIONAL_IMAGE}:latest"
echo ""
echo -e "${BLUE}Image sizes comparison:${NC}"
docker images --format "table {{.Repository}}:{{.Tag}}\t{{.Size}}" | grep -E "(${WASM_IMAGE}|${TRADITIONAL_IMAGE})" | head -3