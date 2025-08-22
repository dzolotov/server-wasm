use anyhow::Result;
use wasmtime::*;

fn main() -> Result<()> {
    println!("╔══════════════════════════════════════════════════════════════╗");
    println!("║         Simple Host App - REAL WASM Execution               ║");
    println!("╚══════════════════════════════════════════════════════════════╝");
    println!();
    
    // Create WASM module with real functions
    let wat = r#"
        (module
            ;; Export memory for string operations
            (memory (export "memory") 1)
            
            ;; Addition
            (func (export "add") (param $a i32) (param $b i32) (result i32)
                local.get $a
                local.get $b
                i32.add
            )
            
            ;; Multiplication
            (func (export "multiply") (param $a i32) (param $b i32) (result i32)
                local.get $a
                local.get $b
                i32.mul
            )
            
            ;; Power calculation
            (func (export "power") (param $base i32) (param $exp i32) (result i32)
                (local $result i32)
                i32.const 1
                local.set $result
                
                (loop $power_loop
                    local.get $exp
                    i32.eqz
                    if
                        local.get $result
                        return
                    end
                    
                    local.get $result
                    local.get $base
                    i32.mul
                    local.set $result
                    
                    local.get $exp
                    i32.const 1
                    i32.sub
                    local.set $exp
                    
                    br $power_loop
                )
                
                local.get $result
            )
            
            ;; Factorial
            (func (export "factorial") (param $n i32) (result i64)
                (local $result i64)
                i64.const 1
                local.set $result
                
                (loop $fact_loop
                    local.get $n
                    i32.const 1
                    i32.le_s
                    if
                        local.get $result
                        return
                    end
                    
                    local.get $result
                    local.get $n
                    i64.extend_i32_s
                    i64.mul
                    local.set $result
                    
                    local.get $n
                    i32.const 1
                    i32.sub
                    local.set $n
                    
                    br $fact_loop
                )
                
                local.get $result
            )
        )
    "#;
    
    // Create engine and compile module
    println!("🔧 Creating WASM engine and compiling module...");
    let engine = Engine::default();
    let module = Module::new(&engine, wat)?;
    
    // Create store and instance
    let mut store = Store::new(&engine, ());
    let instance = Instance::new(&mut store, &module, &[])?;
    
    // Get exported functions
    let add = instance.get_typed_func::<(i32, i32), i32>(&mut store, "add")?;
    let multiply = instance.get_typed_func::<(i32, i32), i32>(&mut store, "multiply")?;
    let power = instance.get_typed_func::<(i32, i32), i32>(&mut store, "power")?;
    let factorial = instance.get_typed_func::<i32, i64>(&mut store, "factorial")?;
    
    println!("✅ WASM module loaded successfully!\n");
    
    println!("═══════════════════════════════════════════════════════════════");
    println!("              Calling WASM Functions from Rust Host           ");
    println!("═══════════════════════════════════════════════════════════════");
    println!();
    
    // Call WASM functions from Rust host
    println!("🧮 Basic Math Operations:");
    
    let result = add.call(&mut store, (10, 5))?;
    println!("   add(10, 5) = {}", result);
    
    let result = multiply.call(&mut store, (6, 7))?;
    println!("   multiply(6, 7) = {}", result);
    
    let result = power.call(&mut store, (2, 10))?;
    println!("   power(2, 10) = {}", result);
    
    println!("\n📊 Factorial Calculations:");
    for n in [5, 10, 15, 20] {
        let result = factorial.call(&mut store, n)?;
        println!("   {}! = {}", n, result);
    }
    
    // Performance test
    println!("\n═══════════════════════════════════════════════════════════════");
    println!("                    Performance Test                          ");
    println!("═══════════════════════════════════════════════════════════════");
    println!();
    
    use std::time::Instant;
    
    // Warm up
    for _ in 0..100 {
        let _ = add.call(&mut store, (42, 13))?;
    }
    
    // Benchmark
    let iterations = 100_000;
    println!("⚡ Running {} iterations of add(42, 13)...", iterations);
    
    let start = Instant::now();
    for _ in 0..iterations {
        let _ = add.call(&mut store, (42, 13))?;
    }
    let duration = start.elapsed();
    
    let ops_per_sec = iterations as f64 / duration.as_secs_f64();
    let ns_per_op = duration.as_nanos() as f64 / iterations as f64;
    
    println!("   • Total time: {:.2?}", duration);
    println!("   • Operations/sec: {:.0}", ops_per_sec);
    println!("   • Time per operation: {:.1}ns", ns_per_op);
    
    // Show memory usage
    if let Some(memory) = instance.get_memory(&mut store, "memory") {
        let pages = memory.size(&store);
        println!("\n💾 Memory Usage:");
        println!("   • Pages: {}", pages);
        println!("   • Size: {}KB", pages * 64);
    }
    
    println!("\n═══════════════════════════════════════════════════════════════");
    println!("                      Architecture                            ");
    println!("═══════════════════════════════════════════════════════════════");
    println!();
    println!("   ┌─────────────────┐");
    println!("   │   Rust Host     │  ← This application");
    println!("   │   (Native)      │");
    println!("   ├─────────────────┤");
    println!("   │   Wasmtime      │  ← WASM Runtime");
    println!("   │   Engine        │");  
    println!("   ├─────────────────┤");
    println!("   │   WASM Module   │  ← Our math functions");
    println!("   │   (Sandboxed)   │");
    println!("   └─────────────────┘");
    println!();
    println!("✅ Host successfully called WASM functions!");
    println!("✅ All calculations performed inside WASM sandbox!");
    println!("✅ This is how real WASM applications work!");
    
    Ok(())
}