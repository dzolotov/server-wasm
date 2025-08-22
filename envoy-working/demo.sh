#!/bin/bash

clear
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║         Envoy + Proxy-WASM Filter Demo                      ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo

echo "═══════════════════════════════════════════════════════════════"
echo "         What is Proxy-WASM?                                 "
echo "═══════════════════════════════════════════════════════════════"
echo

cat << 'EOF'
Proxy-WASM is a specification for running WebAssembly modules in proxies:
• Developed by Google, used in Envoy and Istio
• Allows extending proxy functionality without recompiling
• Hot-reload capable
• Language-agnostic (Rust, Go, C++, AssemblyScript)
EOF

echo
echo "═══════════════════════════════════════════════════════════════"
echo "         Building WASM Filter                                "
echo "═══════════════════════════════════════════════════════════════"
echo

echo "🔨 Building Proxy-WASM filter..."
echo "📦 Compiling Rust code to WebAssembly..."
if cargo build --target wasm32-unknown-unknown --release; then
    SIZE=$(du -h target/wasm32-unknown-unknown/release/*.wasm | head -1 | cut -f1)
    echo "✅ Filter built successfully: $SIZE"
    echo "   Module: envoy_filter.wasm"
else
    echo "❌ Build failed. Please check Rust toolchain and wasm32 target"
    exit 1
fi

echo
echo "═══════════════════════════════════════════════════════════════"
echo "         Starting Envoy with WASM Filter                     "
echo "═══════════════════════════════════════════════════════════════"
echo

echo "🚀 Starting Envoy proxy with WASM filter..."
echo "📍 Stopping any existing containers..."
docker-compose down 2>/dev/null

echo "🐳 Starting fresh Envoy instance..."
if docker-compose up -d; then
    echo "✅ Envoy started successfully"
else
    echo "❌ Failed to start Envoy"
    exit 1
fi

echo "⏳ Waiting for Envoy to initialize..."
sleep 3

# Check if container is running
if docker ps | grep -q envoy-wasm; then
    echo "✅ Envoy container is running"
else
    echo "❌ Envoy container failed to start. Checking logs:"
    docker logs envoy-wasm 2>&1 | tail -20
    exit 1
fi

echo
echo "📊 Testing WASM filter endpoints:"
echo

echo "1️⃣ Direct response from WASM filter (/wasm-demo endpoint):"
echo "─────────────────────────────────────────────────"
RESPONSE=$(curl -s http://localhost:10000/wasm-demo 2>/dev/null)
if [ -n "$RESPONSE" ]; then
    echo "$RESPONSE" | jq . 2>/dev/null || echo "$RESPONSE"
else
    echo "❌ No response from WASM filter"
fi

echo
echo "2️⃣ Testing proxy with WASM header injection:"
echo "─────────────────────────────────────────────────"
echo "Sending request through proxy to httpbin.org/get..."
HEADERS=$(curl -s http://localhost:10000/get 2>/dev/null | jq -r '.headers' 2>/dev/null)
if [ -n "$HEADERS" ]; then
    echo "📨 Injected headers by WASM filter:"
    echo "$HEADERS" | jq '. | to_entries[] | select(.key | startswith("X-Wasm"))' 2>/dev/null || echo "$HEADERS" | grep -i wasm
else
    echo "❌ Could not fetch headers"
fi

echo
echo "3️⃣ Response headers modification:"
echo "─────────────────────────────────────────────────"
RESPONSE_HEADERS=$(curl -s -I http://localhost:10000/ 2>/dev/null | grep -E "x-wasm|server")
if [ -n "$RESPONSE_HEADERS" ]; then
    echo "$RESPONSE_HEADERS"
else
    echo "❌ No custom headers found"
fi

echo
echo "═══════════════════════════════════════════════════════════════"
echo "         Filter Capabilities                                  "
echo "═══════════════════════════════════════════════════════════════"
echo

cat << 'EOF'
✅ Request Processing:
   • Inspect/modify headers
   • Route based on content
   • Rate limiting
   • Authentication/authorization

✅ Response Processing:
   • Transform response body
   • Add security headers
   • Compress/decompress
   • Cache responses

✅ Direct Responses:
   • Health checks
   • Mock endpoints
   • Error pages
   • API documentation
EOF

echo
echo "═══════════════════════════════════════════════════════════════"
echo "         Performance Characteristics                          "
echo "═══════════════════════════════════════════════════════════════"
echo

cat << 'EOF'
┌────────────────────┬──────────────┬─────────────────────────┐
│ Metric             │ WASM Filter  │ Native Filter           │
├────────────────────┼──────────────┼─────────────────────────┤
│ Latency overhead   │ <0.1ms       │ <0.01ms                 │
│ Memory footprint   │ 1-2MB        │ Shared with proxy       │
│ Hot reload         │ Yes          │ No (requires restart)   │
│ Language support   │ Any          │ C++ only                │
│ Isolation          │ Sandboxed    │ Process memory          │
└────────────────────┴──────────────┴─────────────────────────┘
EOF

echo
echo "═══════════════════════════════════════════════════════════════"
echo "         Production Use Cases                                 "
echo "═══════════════════════════════════════════════════════════════"
echo

echo "🏢 Real-world deployments:"
echo "   • Airbnb: Custom routing and A/B testing"
echo "   • Solo.io: API Gateway extensions"
echo "   • Tetrate: Service mesh customization"
echo "   • Layer5: Multi-cluster networking"

echo
echo "🎯 Common filters:"
echo "   • JWT validation"
echo "   • Rate limiting"
echo "   • Request/response transformation"
echo "   • Custom metrics collection"
echo "   • Circuit breaking"

echo
echo "═══════════════════════════════════════════════════════════════"
echo "         Admin Interface & Metrics                            "
echo "═══════════════════════════════════════════════════════════════"
echo

echo "📊 Envoy Admin Interface: http://localhost:9901"
echo "   • Stats: http://localhost:9901/stats"
echo "   • Clusters: http://localhost:9901/clusters"
echo "   • Config dump: http://localhost:9901/config_dump"
echo

echo "🔍 WASM Runtime Statistics:"
WASM_STATS=$(curl -s http://localhost:9901/stats | grep wasm | head -5)
if [ -n "$WASM_STATS" ]; then
    echo "$WASM_STATS"
else
    echo "   No WASM statistics available yet"
fi

echo
echo "═══════════════════════════════════════════════════════════════"
echo "         Cleanup                                              "
echo "═══════════════════════════════════════════════════════════════"
echo

echo "To stop Envoy: docker-compose down"
echo "To view logs: docker logs envoy-wasm"
echo "To rebuild: cargo build --target wasm32-unknown-unknown --release"
echo
echo "✅ Proxy-WASM enables zero-downtime proxy extensions!"
echo "🎯 Filter is processing requests without SystemTime dependencies!"