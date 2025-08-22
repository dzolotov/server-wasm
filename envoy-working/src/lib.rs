use proxy_wasm::traits::*;
use proxy_wasm::types::*;
use log::info;

proxy_wasm::main! {{
    proxy_wasm::set_log_level(LogLevel::Info);
    proxy_wasm::set_root_context(|_| -> Box<dyn RootContext> {
        Box::new(HelloWorldRoot {
            request_counter: 0,
        })
    });
}}

struct HelloWorldRoot {
    request_counter: u32,
}

impl Context for HelloWorldRoot {}

impl RootContext for HelloWorldRoot {
    fn create_http_context(&self, _: u32) -> Option<Box<dyn HttpContext>> {
        Some(Box::new(HelloWorld {
            request_count: self.request_counter,
        }))
    }
    
    fn get_type(&self) -> Option<ContextType> {
        Some(ContextType::HttpContext)
    }
}

struct HelloWorld {
    request_count: u32,
}

impl Context for HelloWorld {}

impl HttpContext for HelloWorld {
    fn on_http_request_headers(&mut self, _: usize, _: bool) -> Action {
        self.request_count += 1;
        info!("WASM filter: processing request #{}", self.request_count);
        
        // Add custom headers with dynamic data
        self.set_http_request_header("x-wasm-filter", Some("active"));
        self.set_http_request_header("x-wasm-requests", Some(&self.request_count.to_string()));
        
        // Check for special path
        if let Some(path) = self.get_http_request_header(":path") {
            if path == "/wasm-demo" {
                let response = format!(
                    r#"{{"message":"Hello from WASM filter!","request_num":{}}}"#,
                    self.request_count
                );
                
                self.send_http_response(
                    200,
                    vec![
                        ("content-type", "application/json"),
                        ("x-powered-by", "proxy-wasm"),
                        ("x-request-number", &self.request_count.to_string()),
                    ],
                    Some(response.as_bytes()),
                );
                return Action::Pause;
            }
        }
        
        Action::Continue
    }
    
    fn on_http_response_headers(&mut self, _: usize, _: bool) -> Action {
        // Add response headers
        self.set_http_response_header("x-wasm-processed", Some("true"));
        Action::Continue
    }
}