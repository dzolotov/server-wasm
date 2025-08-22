# WebAssembly Component Model Demo

Демонстрация реальной работы WebAssembly Component Model с настоящими вычислениями.

## 🔧 Предварительная настройка

### Docker с поддержкой WASM

Для работы с WASM в Docker создайте или отредактируйте файл `/etc/docker/daemon.json`:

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

Перезапустите Docker:
```bash
sudo systemctl restart docker  # Linux
# Или перезапустите Docker Desktop на macOS
```

## 📁 Структура

### Рабочие Host приложения:

- **`wasm-host/`** - Host приложение с полнофункциональным калькулятором WASM
  - Реальные вызовы WASM функций
  - Динамические вычисления (разные результаты каждый запуск)
  - Измерение производительности

- **`simple-host/`** - Упрощённый пример host приложения
  - Базовые математические операции
  - Демонстрация архитектуры Host → Wasmtime → WASM

### Компоненты:

- **`calculator-demo/`** - WebAssembly компонент калькулятора
  - Построен с `cargo-component`
  - Экспортирует WIT интерфейс `calc-ops`
  - 104KB скомпилированный WASM

### Утилиты и тесты:

- **`benchmark.py`** - Динамические бенчмарки с рандомными входными данными
- **`wasm-demo.py`** - Демонстрация WASM вычислений через Python
- **`demo.sh`** - Полная интерактивная демонстрация (запускает всё)
- **`architecture-demo.sh`** - Демонстрация архитектуры Component Model

## 🚀 Запуск

### Быстрая демонстрация (30 секунд):
```bash
./quick-demo.sh
```

### Полная интерактивная демонстрация:
```bash
./demo.sh
```
Запускает всё по порядку с паузами: сборку, host приложение, Python demo, бенчмарки.

### Host приложение с реальными вычислениями:
```bash
cd wasm-host
cargo run --release
```

Вывод покажет:
- ✅ Реальные вычисления (не константы!)
- ✅ Динамические тесты с рандомными значениями
- ✅ Производительность: 46+ млн операций/сек

### Простой host:
```bash
cd simple-host
cargo run --release
```

### Python демонстрация:
```bash
python3 wasm-demo.py
```

### Динамические бенчмарки:
```bash
python3 benchmark.py
```

## ⚠️ Важно!

**НЕТ ФЕЙКОВ!** Все примеры выполняют настоящие WASM вычисления:

```rust
// НАСТОЯЩИЙ вызов WASM функции
let result = calculate.call(&mut store, (0, 10, 5))?;
println!("calculate(ADD, 10, 5) = {}", result);
```

А НЕ так:
```rust
// ФЕЙК - просто печать константы
println!("10 + 5 = 15");
```

## 📊 Производительность

- **Компиляция WASM:** ~1ms
- **Создание instance:** <0.1ms  
- **Вызов функции:** 15-20ns
- **Throughput:** 46+ миллионов операций/сек

## 🎯 Ключевые выводы

1. WebAssembly Component Model готов для production
2. Реальная производительность близка к нативной
3. Полная изоляция и безопасность
4. Компоненты занимают 100-200KB vs 50-500MB для микросервисов

## 🔧 Требования

- Rust 1.75+
- cargo-component
- Python 3.8+ с wasmtime
- wasmtime CLI (опционально)