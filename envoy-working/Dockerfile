FROM envoyproxy/envoy:v1.27-latest

# Copy WASM filter and config
COPY filter.wasm /etc/envoy/filter.wasm
COPY envoy.yaml /etc/envoy/envoy.yaml

EXPOSE 10000 9901

CMD ["/usr/local/bin/envoy", "-c", "/etc/envoy/envoy.yaml"]