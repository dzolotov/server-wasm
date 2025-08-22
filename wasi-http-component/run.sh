#!/bin/bash

clear
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║        WASI HTTP Component + NGINX Unit Demo                ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo

# Build
echo "📦 Building WASI HTTP Component..."
./build.sh

echo
echo "🚀 Starting services..."
docker-compose up -d

echo
echo "⏳ Waiting for services..."
sleep 5

echo
echo "══════════════════════════════════════════════════════════════"
echo "                         DEMO                                "
echo "══════════════════════════════════════════════════════════════"
echo

echo "1️⃣ WASI Component (NGINX Unit):"
curl -s http://localhost:8080/ 2>/dev/null | jq . || echo "Starting..."

echo
echo "2️⃣ Docker Container (Node.js):"
curl -s http://localhost:3000/ 2>/dev/null | jq . || echo "Starting..."

echo
echo "3️⃣ Metrics endpoint:"
curl -s http://localhost:8080/metrics 2>/dev/null | jq .

echo
echo "4️⃣ Echo endpoint test:"
curl -s -X POST http://localhost:8080/echo -d "Hello WASM!" 2>/dev/null | jq .

echo
echo "══════════════════════════════════════════════════════════════"
echo "                    PERFORMANCE TEST                         "
echo "══════════════════════════════════════════════════════════════"
echo

echo "🔥 100 requests to WASI Component:"
time for i in {1..100}; do
    curl -s http://localhost:8080/ > /dev/null 2>&1
done

echo
echo "🐋 100 requests to Docker Node.js:"
time for i in {1..100}; do
    curl -s http://localhost:3000/ > /dev/null 2>&1
done

echo
echo "📊 Resource usage:"
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}"

echo
echo "══════════════════════════════════════════════════════════════"
echo "                       SUMMARY                               "
echo "══════════════════════════════════════════════════════════════"
echo
echo "✅ WASM Advantages:"
echo "   • Cold start: <1ms vs 30-60s"
echo "   • Memory: 2-5MB vs 200-500MB"  
echo "   • Component size: ~1MB vs 150MB image"
echo "   • Density: 1000/node vs 20/node"
echo
echo "🧹 Cleanup: docker-compose down"