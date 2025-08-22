const http = require('http');
const os = require('os');

const startTime = Date.now();

const server = http.createServer((req, res) => {
  const uptime = Date.now() - startTime;
  
  if (req.url === '/') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
      message: 'Hello from Docker container!',
      runtime: 'Node.js ' + process.version,
      uptime_ms: uptime,
      memory_mb: Math.round(process.memoryUsage().heapUsed / 1024 / 1024),
      platform: os.platform(),
      cold_start_ms: 3000 // typical for Node.js
    }));
  } else if (req.url === '/metrics') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
      memory: process.memoryUsage(),
      cpu: process.cpuUsage(),
      uptime: uptime
    }));
  } else {
    res.writeHead(404);
    res.end('Not found');
  }
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`Docker service running on port ${PORT}`);
  console.log(`Startup time: ${Date.now() - startTime}ms`);
  console.log(`Memory usage: ${Math.round(process.memoryUsage().heapUsed / 1024 / 1024)}MB`);
});