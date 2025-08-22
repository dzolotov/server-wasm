# Envoy Proxy with WASM Filter

This example demonstrates a working Envoy proxy with a custom WebAssembly (WASM) filter written in Rust using the proxy-wasm SDK.

## Overview

The example shows how to:
- Build a WASM filter in Rust
- Configure Envoy to load and execute the WASM module
- Process HTTP requests and responses
- Inject custom headers
- Generate direct responses from WASM

## Architecture

```
Client → Envoy Proxy (Port 10000) → WASM Filter → Backend (httpbin.org)
                ↓
         Admin Interface (Port 9901)
```

## Prerequisites

- Rust with `wasm32-unknown-unknown` target
- Docker Desktop 4.15+ with WASM runtime support
- Docker Compose
- curl and jq (for testing)

### Docker Configuration for WASM

To enable WASM runtimes in Docker, create or edit `/etc/docker/daemon.json`:

```json
{
  "features": { 
    "containerd-snapshotter": true 
  },
  "runtimes": {
    "wasmtime": { 
      "runtimeType": "io.containerd.wasmtime.v1" 
    },
    "wasmedge": { 
      "runtimeType": "io.containerd.wasmedge.v1" 
    }
  }
}
```

Restart Docker after making changes:
```bash
sudo systemctl restart docker  # Linux
# Or restart Docker Desktop on macOS
```

## Quick Start

```bash
# Run the demo
./demo.sh

# Or manually:
# 1. Build WASM module
cargo build --target wasm32-unknown-unknown --release

# 2. Start Envoy
docker-compose up -d

# 3. Test endpoints
curl http://localhost:10000/wasm-demo        # Direct WASM response
curl http://localhost:10000/get              # Proxied to httpbin.org
curl http://localhost:9901/stats | grep wasm # WASM statistics
```

## Project Structure

```
envoy-working/
├── Cargo.toml           # Rust dependencies
├── src/
│   └── lib.rs          # WASM filter implementation
├── envoy.yaml          # Envoy configuration
├── docker-compose.yml  # Container orchestration
├── demo.sh            # Interactive demo script
└── README.md          # This file
```

## WASM Filter Features

### 1. Request Processing
- Adds custom headers `x-wasm-filter` and `x-wasm-requests`
- Tracks request count
- Logs request information

### 2. Special Endpoint
- Path `/wasm-demo` returns JSON directly from WASM:
```json
{
  "message": "Hello from WASM filter!",
  "request_num": 1
}
```

### 3. Response Processing
- Adds `x-wasm-processed: true` header to all responses

## Implementation Details

### Key Code (src/lib.rs)

The filter is implemented using proxy-wasm SDK:

```rust
// Root context - created once per worker
struct HelloWorldRoot {
    request_counter: u32,
}

// HTTP context - created per request
struct HelloWorld {
    request_count: u32,
}

impl HttpContext for HelloWorld {
    fn on_http_request_headers(&mut self, _: usize, _: bool) -> Action {
        // Process request headers
        // Add custom headers
        // Check for special paths
        Action::Continue
    }
    
    fn on_http_response_headers(&mut self, _: usize, _: bool) -> Action {
        // Process response headers
        Action::Continue
    }
}
```

### Important Notes

1. **No SystemTime in WASM**: The standard library's `SystemTime` is not available in WASM environment. Use proxy-wasm's built-in functions for time-related operations.

2. **Sandboxed Execution**: WASM modules run in a sandboxed environment with limited access to system resources.

3. **Hot Reload**: Envoy can reload WASM modules without restarting (not demonstrated in this basic example).

## Envoy Configuration

Key configuration in `envoy.yaml`:

```yaml
http_filters:
- name: envoy.filters.http.wasm
  typed_config:
    "@type": type.googleapis.com/envoy.extensions.filters.http.wasm.v3.Wasm
    config:
      root_id: hello_world
      vm_config:
        vm_id: hello_world
        runtime: "envoy.wasm.runtime.v8"
        code:
          local:
            filename: "/etc/envoy/filter.wasm"
```

## Testing

### Basic Tests

```bash
# Test WASM direct response
curl http://localhost:10000/wasm-demo

# Test proxy with header injection
curl -v http://localhost:10000/get

# Check response headers
curl -I http://localhost:10000/

# View WASM metrics
curl -s http://localhost:9901/stats | grep wasm
```

### Expected Results

1. **Direct WASM response** returns JSON with request counter
2. **Proxied requests** include injected headers `X-Wasm-Filter` and `X-Wasm-Requests`
3. **All responses** have `x-wasm-processed: true` header

## Troubleshooting

### Container won't start
```bash
# Check logs
docker logs envoy-wasm

# Common issues:
# - WASM module not found: rebuild with cargo
# - Port already in use: change ports in docker-compose.yml
# - SystemTime error: ensure no time-related std functions are used
```

### WASM filter not processing
```bash
# Verify WASM module is loaded
curl http://localhost:9901/config_dump | grep wasm

# Check runtime stats
curl http://localhost:9901/stats | grep wasm.envoy.wasm.runtime
```

## Performance Characteristics

- **Latency overhead**: <0.1ms per request
- **Memory footprint**: ~1-2MB per filter instance
- **Startup time**: <100ms for WASM module initialization

## Production Considerations

1. **Error Handling**: Implement proper error handling and fallback behavior
2. **Metrics**: Export custom metrics for monitoring
3. **Rate Limiting**: Consider implementing rate limiting in WASM
4. **Caching**: WASM can implement response caching logic
5. **Security**: Validate and sanitize all inputs

## References

- [Proxy-WASM Specification](https://github.com/proxy-wasm/spec)
- [Envoy Proxy-WASM Documentation](https://www.envoyproxy.io/docs/envoy/latest/configuration/http/http_filters/wasm_filter)
- [proxy-wasm-rust-sdk](https://github.com/proxy-wasm/proxy-wasm-rust-sdk)

## License

Example code for educational purposes.