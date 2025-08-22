use wasmtime::*;

fn main() -> anyhow::Result<()> {
    // Exact WAT code from main.rs (first part only)
    let wat = r#"
        (module
            ;; Calculate function - takes operation type and two operands
            (func (export "test_add") (param $a i32) (param $b i32) (result i32)
                local.get $a
                local.get $b
                i32.add
            )
        )
    "#;
    
    let engine = Engine::default();
    let module = Module::new(&engine, wat)?;
    let mut store = Store::new(&engine, ());
    let instance = Instance::new(&mut store, &module, &[])?;
    
    let test_add = instance.get_typed_func::<(i32, i32), i32>(&mut store, "test_add")?;
    let result = test_add.call(&mut store, (10, 5))?;
    println!("Direct test: 10 + 5 = {}", result);
    
    Ok(())
}