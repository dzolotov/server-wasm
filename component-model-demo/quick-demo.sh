#!/bin/bash

clear
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║        WebAssembly Component Model - Quick Demo             ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo

# 1. Показываем размер компонента
echo "📦 Component Size:"
ls -lh calculator-demo/target/wasm32-wasip1/release/*.wasm 2>/dev/null | awk '{print "   WASM Component: " $5}' || echo "   Not built yet"
echo

# 2. Запускаем Host
echo "🚀 Running WASM Host (показываем только ключевые результаты):"
echo
cd wasm-host && cargo run --release 2>/dev/null | grep -E "Dynamic Test|Random|✅|Operations/sec" | head -10
cd ..
echo

# 3. Python Demo
echo "🐍 Python WASM Demo:"
python3 wasm-demo.py 2>/dev/null | grep -E "add|multiply|power|Performance|startup" | head -8
echo

# 4. Бенчмарки
echo "📊 Performance Benchmarks:"
python3 benchmark.py 2>/dev/null | grep -E "Prime|Collatz|Average|Speedup:" | head -8
echo

echo "✅ Demo Complete! Use ./demo.sh for interactive step-by-step demo."