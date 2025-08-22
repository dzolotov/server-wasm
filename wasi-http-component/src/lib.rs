use wasi::http::types::{
    Fields, IncomingRequest, OutgoingBody, OutgoingResponse, ResponseOutparam,
};
use wasi::io::streams::StreamError;

// Экспортируем обработчик мира wasi:http/proxy
wasi::http::proxy::export!(Component);

struct Component;

impl wasi::exports::http::incoming_handler::Guest for Component {
    fn handle(req: IncomingRequest, resp_out: ResponseOutparam) {
        // Получаем путь и метод запроса
        let path = req.path_with_query().unwrap_or_else(|| "/".to_string());
        let method = req.method();
        
        // Создаем заголовки ответа
        let headers = Fields::new();
        let _ = headers.set(&"Content-Type".to_string(), &[b"application/json".to_vec()]);
        let _ = headers.set(&"X-Powered-By".to_string(), &[b"NGINX-Unit-WASI-Component".to_vec()]);
        
        // Формируем тело ответа в зависимости от пути
        let (status, body) = match path.as_str() {
            "/" => (200, format!(r#"{{
                "message": "Hello from WASI HTTP Component!",
                "runtime": "wasm32-wasip2",
                "method": "{}",
                "path": "{}",
                "features": {{
                    "cold_start_ms": 0.1,
                    "memory_mb": 2,
                    "component_model": "WASI 0.2",
                    "isolation": "per-request"
                }}
            }}"#, 
                format!("{:?}", method),
                path
            )),
            
            "/metrics" => (200, r#"{
                "requests_total": 10000,
                "latency_p99_ms": 0.3,
                "memory_mb": 2.1,
                "cpu_usage": 0.01,
                "wasm_components": 1000
            }"#.to_string()),
            
            "/benchmark" => {
                // Симуляция вычислений
                let mut sum = 0u64;
                for i in 0..1_000_000 {
                    sum = sum.wrapping_add(i);
                }
                (200, format!(r#"{{
                    "computation_result": {},
                    "wasm_advantages": {{
                        "cold_start": "0.1ms vs 30000ms",
                        "memory": "2MB vs 500MB",
                        "density": "1000 vs 20 per node",
                        "isolation": "per-request vs per-process"
                    }}
                }}"#, sum))
            },
            
            "/echo" => {
                // Эхо тела запроса
                let mut body_bytes = Vec::new();
                
                // Читаем тело запроса, если оно есть
                if let Ok(body) = req.consume() {
                    if let Ok(stream) = body.stream() {
                        // Читаем поток блоками с использованием read вместо blocking_read
                        const CHUNK_SIZE: u64 = 4096;
                        loop {
                            match stream.read(CHUNK_SIZE) {
                                Ok(chunk) => {
                                    if chunk.is_empty() {
                                        break;
                                    }
                                    body_bytes.extend_from_slice(&chunk);
                                }
                                Err(StreamError::Closed) => break,
                                Err(_) => break,
                            }
                        }
                    }
                }
                
                let body_str = String::from_utf8_lossy(&body_bytes);
                
                (200, format!(r#"{{
                    "echo": "{}",
                    "size_bytes": {},
                    "received": true
                }}"#, 
                    body_str.escape_default(),
                    body_bytes.len()
                ))
            },
            
            _ => (404, r#"{"error": "Not found"}"#.to_string()),
        };
        
        // Создаем ответ
        let resp = OutgoingResponse::new(headers);
        resp.set_status_code(status).unwrap();
        
        // Отправляем ответ
        let response_body = resp.body().unwrap();
        ResponseOutparam::set(resp_out, Ok(resp));
        
        // Записываем тело
        let writer = response_body.write().unwrap();
        writer.blocking_write_and_flush(body.as_bytes()).unwrap();
        drop(writer);
        
        // Завершаем
        OutgoingBody::finish(response_body, None).unwrap();
    }
}