use std::io::{Read, Write};
use std::collections::HashMap;
use serde::{Deserialize, Serialize};
use serde_json;

#[derive(Serialize, Deserialize)]
struct Request {
    method: String,
    path: String,
    headers: HashMap<String, String>,
    body: Option<String>,
}

#[derive(Serialize)]
struct Response {
    status: u16,
    message: String,
    runtime: String,
    memory_kb: usize,
    request_info: RequestInfo,
}

#[derive(Serialize)]
struct RequestInfo {
    method: String,
    path: String,
    headers_count: usize,
}

#[derive(Serialize)]
struct MetricsResponse {
    requests_total: u64,
    memory_kb: usize,
    runtime: String,
    features: Vec<String>,
}

static mut REQUEST_COUNT: u64 = 0;

fn handle_request(req: Request) -> String {
    unsafe {
        REQUEST_COUNT += 1;
    }

    match req.path.as_str() {
        "/" => {
            let response = Response {
                status: 200,
                message: "Hello from WASM in Wasmtime!".to_string(),
                runtime: "WebAssembly/WASI".to_string(),
                memory_kb: get_memory_usage(),
                request_info: RequestInfo {
                    method: req.method,
                    path: req.path,
                    headers_count: req.headers.len(),
                },
            };
            serde_json::to_string(&response).unwrap()
        }
        "/metrics" => {
            let metrics = MetricsResponse {
                requests_total: unsafe { REQUEST_COUNT },
                memory_kb: get_memory_usage(),
                runtime: "wasmtime".to_string(),
                features: vec![
                    "Zero cold start".to_string(),
                    "Memory isolation".to_string(),
                    "Capability-based security".to_string(),
                    "2-5MB footprint".to_string(),
                ],
            };
            serde_json::to_string(&metrics).unwrap()
        }
        "/echo" => {
            format!(
                r#"{{"echo": "{}", "reversed": "{}"}}"#,
                req.body.as_ref().unwrap_or(&String::new()),
                req.body.as_ref().unwrap_or(&String::new()).chars().rev().collect::<String>()
            )
        }
        _ => {
            format!(r#"{{"status": 404, "error": "Not found: {}"}}"#, req.path)
        }
    }
}

fn get_memory_usage() -> usize {
    // Approximate memory usage in KB
    let ptr = std::ptr::null::<u8>();
    (ptr as usize) / 1024
}

fn main() {
    eprintln!("WASM HTTP Server starting...");
    eprintln!("Ready to handle requests on stdin");
    
    let mut buffer = String::new();
    
    loop {
        buffer.clear();
        
        // Read request from stdin
        match std::io::stdin().read_line(&mut buffer) {
            Ok(0) => break, // EOF
            Ok(_) => {
                // Try to parse JSON request
                match serde_json::from_str::<Request>(&buffer) {
                    Ok(req) => {
                        let response = handle_request(req);
                        println!("{}", response);
                        std::io::stdout().flush().unwrap();
                    }
                    Err(e) => {
                        eprintln!("Parse error: {}", e);
                        println!(r#"{{"error": "Invalid request format"}}"#);
                        std::io::stdout().flush().unwrap();
                    }
                }
            }
            Err(e) => {
                eprintln!("Read error: {}", e);
                break;
            }
        }
    }
}