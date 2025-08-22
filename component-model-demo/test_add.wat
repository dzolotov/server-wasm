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
    i32.const -1
  )
)