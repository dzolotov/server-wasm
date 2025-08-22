#[allow(warnings)]
mod bindings;

use bindings::exports::component::calculator_demo::calc_ops::{Calculation, CalcResult, Guest};

struct Component;

impl Guest for Component {
    fn calculate(calc: Calculation) -> CalcResult {
        let value = match calc.operation.as_str() {
            "add" | "+" => calc.a + calc.b,
            "subtract" | "-" => calc.a - calc.b,
            "multiply" | "*" => calc.a * calc.b,
            "divide" | "/" => {
                if calc.b != 0.0 {
                    calc.a / calc.b
                } else {
                    f64::NAN
                }
            }
            "power" | "^" => calc.a.powf(calc.b),
            _ => {
                return CalcResult {
                    value: 0.0,
                    description: format!("Unknown operation: {}", calc.operation),
                }
            }
        };
        
        CalcResult {
            value,
            description: format!("{} {} {} = {}", calc.a, calc.operation, calc.b, value),
        }
    }
    
    fn factorial(n: u32) -> u64 {
        match n {
            0 | 1 => 1,
            _ => {
                let mut result = 1u64;
                for i in 2..=n as u64 {
                    result = result.saturating_mul(i);
                }
                result
            }
        }
    }
    
    fn fibonacci(n: u32) -> Vec<u64> {
        let mut seq = Vec::new();
        if n == 0 {
            return seq;
        }
        
        seq.push(0);
        if n == 1 {
            return seq;
        }
        
        seq.push(1);
        for _ in 2..n {
            let next = seq[seq.len() - 1].saturating_add(seq[seq.len() - 2]);
            seq.push(next);
        }
        
        seq
    }
}

bindings::export!(Component with_types_in bindings);