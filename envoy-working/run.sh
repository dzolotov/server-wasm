#!/bin/bash

echo "=== Envoy + WASM Filter Demo ==="
echo

# Build WASM filter
echo "1. Building WASM filter..."
cargo build --target wasm32-unknown-unknown --release
cp target/wasm32-unknown-unknown/release/envoy_filter.wasm filter.wasm
echo "   ✓ Filter size: $(du -h filter.wasm | cut -f1)"

# Build Docker image
echo
echo "2. Building Docker image with Envoy..."
docker build -t envoy-wasm-demo .

# Run Envoy with WASM
echo
echo "3. Starting Envoy with WASM filter..."
docker run -d --name envoy-wasm \
  -p 10000:10000 \
  -p 9901:9901 \
  envoy-wasm-demo

echo "   ✓ Envoy started"
echo

# Wait for startup
sleep 2

echo "4. Testing endpoints:"
echo
echo "a) WASM filter direct response (/wasm-demo):"
curl -s http://localhost:10000/wasm-demo | jq .

echo
echo "b) Proxied request with WASM processing:"
curl -s -I http://localhost:10000/get | grep "x-wasm"

echo
echo "5. Envoy admin stats:"
curl -s http://localhost:9901/stats/prometheus | grep wasm | head -5

echo
echo "6. Performance test (1000 requests):"
time for i in {1..1000}; do
  curl -s http://localhost:10000/wasm-demo > /dev/null
done

echo
echo "=== Key Benefits ==="
echo "• Zero cold start for filter activation"
echo "• Process millions of requests with minimal overhead"
echo "• Safe extensibility without recompiling Envoy"
echo "• Per-request isolation"

echo
echo "Cleanup: docker stop envoy-wasm && docker rm envoy-wasm"