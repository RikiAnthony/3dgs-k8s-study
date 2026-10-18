const http = require("node:http");
const os = require("node:os");

const port = 8000;
const instanceId = os.hostname();
const startupDelayMs = Number.parseInt(process.env.STARTUP_DELAY_MS ?? "0", 10);

let isShuttingDown = false;

const server = http.createServer((request, response) => {
  if (request.url === "/health") {
    const statusCode = isShuttingDown ? 503 : 200;

    response.writeHead(statusCode, {
      "Content-Type": "application/json",
    });

    response.end(
      JSON.stringify({
        status: isShuttingDown ? "shutting_down" : "ok",
        instance: instanceId,
      }),
    );

    return;
  }

  if (request.url === "/cpu") {
    const startedAt = Date.now();
    let result = 0;

    while (Date.now() - startedAt < 100) {
      result += Math.sqrt(Math.random());
    }

    response.writeHead(200, {
      "Content-Type": "text/plain; charset=utf-8",
    });

    response.end(`CPU work completed by: ${instanceId} (${result})\n`);

    return;
  }

  if (request.url === "/slow") {
    console.log(`Slow request started: ${instanceId}`);

    setTimeout(() => {
      response.writeHead(200, {
        "Content-Type": "text/plain; charset=utf-8",
      });

      response.end(`Slow response from 3DGS API: ${instanceId}\n`);
      console.log(`Slow request completed: ${instanceId}`);
    }, 10000);

    return;
  }

  response.writeHead(200, {
    "Content-Type": "text/plain; charset=utf-8",
  });

  response.end(`Hello from 3DGS API v2: ${instanceId}\n`);
});

console.log(`Waiting ${startupDelayMs}ms before starting server`);

setTimeout(() => {
  server.listen(port, "0.0.0.0", () => {
    console.log(`Server listening on http://0.0.0.0:${port}`);
  });
}, startupDelayMs);

process.on("SIGTERM", () => {
  if (isShuttingDown) {
    return;
  }

  isShuttingDown = true;
  console.log("SIGTERM received: starting graceful shutdown");

  if (!server.listening) {
    console.log("HTTP server has not started: exiting");
    process.exit(0);
  }

  server.close(() => {
    console.log("HTTP server closed: exiting");
    process.exit(0);
  });
});
