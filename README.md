# WebAssembly Server Examples - OTUS Highload Architect

Полный набор примеров WebAssembly для высоконагруженных серверных систем.

## 🚀 Быстрый старт

```bash
# Запуск главной демонстрации (все примеры по очереди)
./DEMO.sh

# Или запуск отдельных примеров:
cd <example-directory>
./run.sh
```

## 📁 Структура примеров

### 1. **envoy-working/** - Envoy + Proxy-WASM Filter ✅
Полностью работающий пример с Envoy и WASM фильтром.

```bash
cd envoy-working
cargo build --target wasm32-unknown-unknown --release
docker-compose up
# Тест: curl http://localhost:10000/wasm-demo
```

**Что демонстрирует:**
- Direct response от WASM фильтра
- Добавление заголовков при проксировании
- Zero cold start для фильтров
- Размер фильтра: 103KB

### 2. **wasi-http-component/** - NGINX Unit + WASI 0.2 Component
Современный подход с cargo-component и WASI HTTP.

```bash
cd wasi-http-component
cargo component build --release
docker-compose up
# Тест: curl http://localhost:8080/
```

**Что демонстрирует:**
- WASI 0.2 Component Model
- wasi:http/proxy world
- Streaming и echo endpoints
- Сравнение с Node.js в реальном времени

### 3. **wasmtime-docker/** - Docker с Native WASM Runtime
Три способа запуска WASM в Docker.

```bash
cd wasmtime-docker
# Вариант 1: Docker с WASM runtime
./run-docker-wasm.sh

# Вариант 2: Wasmtime в контейнере
./run.sh
```

**Что демонстрирует:**
- Docker --runtime=io.containerd.wasmedge.v1
- Docker --runtime=io.containerd.wasmtime.v1
- Wasmtime emulation в контейнере
- Сравнение производительности

### 4. **component-model-demo/** - Component Model Interaction
Консольное приложение с взаимодействием компонентов.

```bash
cd component-model-demo
./build.sh
./run.sh
```

**Что демонстрирует:**
- WIT (WebAssembly Interface Types) определения
- Композиция компонентов
- Host-guest взаимодействие
- Calculator и String Processor компоненты
- Cross-component вызовы

### 5. **simple-comparison/** - Docker vs WASM Benchmark
Наглядное сравнение производительности.

```bash
cd simple-comparison
./run-comparison.sh
```

**Что демонстрирует:**
- Cold start: WASM <1ms vs Docker 30-60s
- Memory: WASM 2-5MB vs Docker 200-500MB
- Реальные метрики в живую

### 6. **performance-benchmark/** - Comprehensive Benchmark Suite
Полный набор бенчмарков из презентации.

```bash
cd performance-benchmark
./benchmark.sh
```

**Что демонстрирует:**
- Детальное сравнение всех метрик
- TCO анализ для 1000 микросервисов
- Production case studies (ZEISS, Adobe, SingleStore)

## 📊 Ключевые метрики

| Метрика | Docker | WASM | Улучшение |
|---------|--------|------|-----------|
| Cold Start | 30-60s | <1ms | **50,000x** |
| Memory | 200-500MB | 2-5MB | **100x** |
| Image Size | 150MB | 100KB-1MB | **150-1500x** |
| Плотность | 20/node | 1000/node | **50x** |
| Изоляция | Process | Per-request | **+++** |

## 💰 Экономика для 1000 микросервисов

```
Docker: 50 nodes × $100 = $5,000/месяц
WASM:    5 nodes × $100 = $500/месяц
Экономия: $4,500/месяц (90%)
```

## 🎯 Демонстрация на лекции

### Последовательность показа:

1. **Запустить главное демо:**
   ```bash
   ./DEMO.sh
   ```
   Это покажет все примеры по очереди с объяснениями.

2. **Или показать отдельные примеры:**

   **Начать с Envoy (самый простой):**
   ```bash
   cd envoy-working && docker-compose up
   ```

   **Показать современный WASI HTTP:**
   ```bash
   cd wasi-http-component && docker-compose up
   ```

   **Продемонстрировать Component Model:**
   ```bash
   cd component-model-demo && ./run.sh
   ```

   **Завершить бенчмарками:**
   ```bash
   cd performance-benchmark && ./benchmark.sh
   ```

## 📚 Технологии в примерах

- **Envoy + Proxy-WASM**: Расширения для API Gateway
- **NGINX Unit + WASI 0.2**: Современный Component Model
- **Wasmtime**: Standalone WASM runtime
- **cargo-component**: Официальный инструмент для WASI компонентов
- **Docker + WASM**: Native runtime support
- **WIT**: WebAssembly Interface Types

## ⚠️ Требования

- Rust 1.89+ с targets: 
  - wasm32-unknown-unknown
  - wasm32-wasip1
  - wasm32-wasip2
- Docker Desktop 4.15+ с поддержкой WASM runtime
- Docker Compose
- cargo-component для WASI примеров
- wasmtime (опционально)
- 1GB свободного места

## 🛠️ Установка зависимостей

### Настройка Docker для WASM Runtime

Для включения WASM рантаймов в Docker, создайте или отредактируйте файл `/etc/docker/daemon.json`:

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

После изменения конфигурации перезапустите Docker:
```bash
# Linux
sudo systemctl restart docker

# macOS (Docker Desktop)
# Перезапустите Docker Desktop через GUI
```

Для Docker Desktop также включите:
1. **Settings** → **Features** → **Use containerd for pulling and storing images** ✅
2. **Experimental** → **Enable Docker WASM** ✅

### Установка Rust и инструментов

```bash
# Rust WASM targets
rustup target add wasm32-unknown-unknown wasm32-wasip1 wasm32-wasip2

# cargo-component для WASI
cargo install cargo-component

# wasmtime runtime (опционально)
curl https://wasmtime.dev/install.sh -sSf | bash

# wasm-tools для анализа (опционально)
cargo install wasm-tools

# Проверка поддержки WASM в Docker
docker info | grep -i wasm
docker system info --format '{{.Runtimes}}'
```

## 🔗 Полезные ссылки

- [WASI 0.2 Spec](https://github.com/WebAssembly/WASI)
- [Proxy-WASM Spec](https://github.com/proxy-wasm/spec)
- [NGINX Unit WASI](https://unit.nginx.org/howto/wasm/)
- [cargo-component](https://github.com/bytecodealliance/cargo-component)
- [SpinKube](https://spinkube.dev)
- [wasmCloud](https://wasmcloud.com)

## 📈 Production Success Stories

**ZEISS (Manufacturing)**
- 60% cost reduction on Azure
- SpinKube for batch processing

**Adobe (Creative Cloud)**
- 60% compute cost savings
- wasmCloud for multi-tenancy

**SingleStore (Database)**
- 7.9M upserts/sec (6x Cassandra)
- 100x faster JSON queries

---
*Примеры подготовлены для открытого урока OTUS Highload Architect*
*WebAssembly на сервере: революция высокой производительности*