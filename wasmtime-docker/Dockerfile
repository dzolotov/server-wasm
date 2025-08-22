# =====================================
# Optimized WASM + Wasmtime Dockerfile
# =====================================

# Stage 1: Build WASM artifact
FROM rust:1.89-slim AS wasm-builder

WORKDIR /build

# Install WASI target
RUN rustup target add wasm32-wasip1

# Copy source files
COPY Cargo.toml Cargo.lock ./
COPY src ./src

# Build WASM module
RUN cargo build --target wasm32-wasip1 --release --locked

# Verify the WASM module is built
RUN ls -la target/wasm32-wasip1/release/

# Stage 2: WASM-only runtime (for Docker WASM)
FROM scratch AS wasm-only

# Copy WASM artifact
COPY --from=wasm-builder /build/target/wasm32-wasip1/release/wasm-http-server.wasm /server.wasm

ENTRYPOINT ["/server.wasm"]

# Stage 3: Traditional runtime with Wasmtime
FROM ubuntu:24.04 AS runtime

# Install dependencies
RUN apt-get update && apt-get install -y \
    curl \
    ca-certificates \
    xz-utils \
    netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# Install Wasmtime (latest stable)
RUN ARCH=$(uname -m) && \
    if [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then \
        WASMTIME_ARCH="aarch64"; \
    else \
        WASMTIME_ARCH="x86_64"; \
    fi && \
    WASMTIME_VERSION="v27.0.0" && \
    curl -sSf -L https://github.com/bytecodealliance/wasmtime/releases/download/${WASMTIME_VERSION}/wasmtime-${WASMTIME_VERSION}-${WASMTIME_ARCH}-linux.tar.xz -o wasmtime.tar.xz && \
    tar -xf wasmtime.tar.xz && \
    mv wasmtime-${WASMTIME_VERSION}-${WASMTIME_ARCH}-linux/wasmtime /usr/local/bin/ && \
    rm -rf wasmtime.tar.xz wasmtime-${WASMTIME_VERSION}-*-linux && \
    wasmtime --version

WORKDIR /app

# Copy WASM artifact from builder
COPY --from=wasm-builder /build/target/wasm32-wasip1/release/wasm-http-server.wasm ./server.wasm

# Create simple HTTP server wrapper
COPY <<'EOF' /app/http-server.sh
#!/bin/bash

PORT=${PORT:-8080}
echo "Starting WASM HTTP Server on port $PORT with Wasmtime..."
echo "WASM module: $(ls -la /app/server.wasm)"
echo "Wasmtime version: $(wasmtime --version)"
echo ""

# Simple HTTP server using netcat and wasmtime
while true; do
    {
        # Read HTTP request
        read -r method path version
        
        # Skip headers
        while IFS= read -r header; do
            header=$(echo "$header" | tr -d '\r\n')
            [ -z "$header" ] && break
        done
        
        # Read body for POST requests
        body=""
        if [ "$method" = "POST" ]; then
            read -r -n 1024 body
        fi
        
        # Create JSON request for WASM module
        json_request=$(cat <<EOJ
{"method":"$method","path":"$path","headers":{},"body":"$body"}
EOJ
)
        
        # Execute WASM module
        wasm_response=$(echo "$json_request" | wasmtime run --wasi-modules=wasi-common /app/server.wasm 2>/dev/null || echo '{"error":"WASM execution failed"}')
        
        # Send HTTP response
        cat <<EOH
HTTP/1.1 200 OK
Content-Type: application/json
Content-Length: ${#wasm_response}
Connection: close
Access-Control-Allow-Origin: *

$wasm_response
EOH
    } | nc -l -p "$PORT" -q 1
done
EOF

RUN chmod +x /app/http-server.sh

# Test WASM module works
RUN echo '{"method":"GET","path":"/","headers":{},"body":null}' | wasmtime run /app/server.wasm

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:${PORT:-8080}/ || exit 1

EXPOSE ${PORT:-8080}

CMD ["/app/http-server.sh"]