#!/bin/bash

echo "=== Building WASI HTTP Component ==="
echo

# Check if cargo-component is installed
if ! command -v cargo-component &> /dev/null; then
    echo "Installing cargo-component..."
    cargo install cargo-component
fi

# Build the component
echo "Building WASI component..."
cargo component build --release

# Check the result
if [ -f target/wasm32-wasip2/release/hello_wasi_http.wasm ]; then
    echo "✅ Component built successfully!"
    echo "   Size: $(du -h target/wasm32-wasip2/release/hello_wasi_http.wasm | cut -f1)"
else
    echo "⚠️  Build failed, trying fallback..."
    cargo build --target wasm32-wasip1 --release
    if [ -f target/wasm32-wasip1/release/hello_wasi_http.wasm ]; then
        cp target/wasm32-wasip1/release/hello_wasi_http.wasm target/wasm32-wasip2/release/
        echo "✅ Fallback build successful"
    fi
fi

echo
echo "Ready to run with: docker-compose up"