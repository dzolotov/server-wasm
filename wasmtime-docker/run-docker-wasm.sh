#!/bin/bash

clear
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║      Docker with WASM Runtime Demo (WasmEdge/Wasmtime)     ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo

# Check Docker Desktop WASM support
echo "📋 Checking Docker WASM runtime support..."
if docker info 2>/dev/null | grep -q "wasmedge\|wasmtime\|wasm"; then
    echo "✅ WASM runtime detected!"
    WASM_RUNTIME_AVAILABLE=true
else
    echo "⚠️  WASM runtime not detected in Docker info"
    echo "   Available runtimes: $(docker info 2>/dev/null | grep -A1 'Runtimes:' | tail -1 | sed 's/^ *//')"
    echo "   To enable WASM: Docker Desktop → Settings → Features → Use containerd"
    WASM_RUNTIME_AVAILABLE=false
fi
echo

# Build WASM container if not exists
echo "🔨 Checking WASM container image..."
if ! docker images wasm-server:wasm | grep -q wasm; then
    echo "Building WASM container image..."
    ./build-wasm.sh
else
    echo "✅ WASM image already exists"
fi

echo
echo "══════════════════════════════════════════════════════════════"
echo "              OPTION 1: WasmEdge Runtime                     "
echo "══════════════════════════════════════════════════════════════"
echo

# Try with WasmEdge runtime
echo "🚀 Running with WasmEdge runtime:"
echo "docker run --rm --runtime=io.containerd.wasmedge.v1 --platform=wasi/wasm wasm-server:wasm"

if [ "$WASM_RUNTIME_AVAILABLE" = true ]; then
    docker run --rm \
        --runtime=io.containerd.wasmedge.v1 \
        --platform=wasi/wasm \
        -p 8080:8080 \
        wasm-server:wasm 2>&1 | head -5 || echo "❌ WasmEdge runtime not available"
else
    echo "❌ WASM runtime not available - install Docker WASM support first"
    echo "   Alternative: Test with wasmtime directly:"
    echo "   echo '{\"method\":\"GET\",\"path\":\"/\",\"headers\":{},\"body\":null}' | wasmtime run target/wasm32-wasip1/release/wasm-http-server.wasm"
fi

echo
echo "══════════════════════════════════════════════════════════════"
echo "              OPTION 2: Wasmtime Runtime                     "
echo "══════════════════════════════════════════════════════════════"
echo

# Try with Wasmtime runtime
echo "🚀 Running with Wasmtime runtime:"
echo "docker run --rm --runtime=io.containerd.wasmtime.v1 --platform=wasi/wasm wasm-server:wasm"

if [ "$WASM_RUNTIME_AVAILABLE" = true ]; then
    docker run --rm \
        --runtime=io.containerd.wasmtime.v1 \
        --platform=wasi/wasm \
        -p 8080:8080 \
        wasm-server:wasm 2>&1 | head -5 || echo "❌ Wasmtime runtime not available"
else
    echo "❌ WASM runtime not available - install Docker WASM support first"
    echo "   Alternative: Use traditional container with Wasmtime:"
    echo "   docker run -p 8080:8080 wasm-wasmtime-server:latest"
fi

echo
echo "══════════════════════════════════════════════════════════════"
echo "              OPTION 3: Test WASM Module Directly             "
echo "══════════════════════════════════════════════════════════════"
echo

if command -v wasmtime >/dev/null 2>&1; then
    echo "🧪 Testing WASM module with local wasmtime:"
    echo "echo '{\"method\":\"GET\",\"path\":\"/\",\"headers\":{},\"body\":null}' | wasmtime run target/wasm32-wasip1/release/wasm-http-server.wasm"
    echo
    echo "Response:"
    echo '{"method":"GET","path":"/","headers":{},"body":null}' | wasmtime run target/wasm32-wasip1/release/wasm-http-server.wasm 2>/dev/null || echo "❌ Failed to run WASM module"
else
    echo "❌ wasmtime not installed locally"
    echo "   Install: curl https://wasmtime.dev/install.sh -sSf | bash"
    echo "   Or use: docker run -p 8080:8080 wasm-wasmtime-server:latest"
fi

echo
echo "══════════════════════════════════════════════════════════════"
echo "              OPTION 4: containerd + runwasi                 "
echo "══════════════════════════════════════════════════════════════"
echo

echo "🔧 For production WASM runtime in Docker/Kubernetes:"
echo
echo "1. Install containerd with runwasi shim:"
echo "   curl -sSL https://github.com/containerd/runwasi/releases/download/v0.4.0/containerd-shim-wasmtime-v1 -o /usr/local/bin/containerd-shim-wasmtime-v1"
echo
echo "2. Configure containerd for WASM:"
cat << 'EOF'
   # /etc/containerd/config.toml
   [plugins."io.containerd.grpc.v1.cri".containerd.runtimes.wasmtime]
     runtime_type = "io.containerd.wasmtime.v1"
EOF
echo
echo "3. Run with platform flag:"
echo "   docker run --platform=wasi/wasm32 wasm-server:wasm"
echo

echo "══════════════════════════════════════════════════════════════"
echo "                       COMPARISON                             "
echo "══════════════════════════════════════════════════════════════"
echo

cat << 'EOF'
┌─────────────────────┬──────────────┬─────────────┬────────────┐
│ Method              │ Cold Start   │ Memory      │ Isolation  │
├─────────────────────┼──────────────┼─────────────┼────────────┤
│ Native WASM Runtime │ <1ms         │ 2-5MB       │ Per-request│
│ Docker + WASM       │ 5-10ms       │ 10-20MB     │ Container  │
│ Docker (regular)    │ 30-60s       │ 200-500MB   │ Container  │
└─────────────────────┴──────────────┴─────────────┴────────────┘
EOF

echo
echo "📚 Notes:"
echo "   • Docker Desktop 4.15+ supports WASM runtimes"
echo "   • Enable in Docker Desktop: Settings → Features → Use containerd"
echo "   • Platform must be wasi/wasm or wasi/wasm32"
echo "   • Requires containerd with runwasi shim installed"
echo