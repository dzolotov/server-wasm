import wasmtime

# Extract just the calculate function from main.rs
wat = """
(module
    (func (export "calculate") (param $op i32) (param $a i32) (param $b i32) (result i32)
        local.get $op
        i32.const 0
        i32.eq
        if  ;; ADD
            local.get $a
            local.get $b
            i32.add
            return
        end
        
        local.get $op
        i32.const 1
        i32.eq
        if  ;; SUB
            local.get $a
            local.get $b
            i32.sub
            return
        end
        
        local.get $op
        i32.const 2
        i32.eq
        if  ;; MUL
            local.get $a
            local.get $b
            i32.mul
            return
        end
        
        i32.const -999  ;; Unknown operation
    )
)
"""

engine = wasmtime.Engine()
module = wasmtime.Module(engine, wat)
store = wasmtime.Store(engine)
instance = wasmtime.Instance(store, module, [])

calculate = instance.exports(store)['calculate']

# Test all operations
print("Testing operations:")
print(f"ADD (0, 10, 5) = {calculate(store, 0, 10, 5)}")  # Should be 15
print(f"SUB (1, 10, 5) = {calculate(store, 1, 10, 5)}")  # Should be 5
print(f"MUL (2, 10, 5) = {calculate(store, 2, 10, 5)}")  # Should be 50