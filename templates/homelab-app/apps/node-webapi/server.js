const { createServer } = require("node:http");

createServer((req, res) => {
  res.end(req.url === "/healthz" ? "ok" : "hello from api");
}).listen(process.env.PORT || 8080);
