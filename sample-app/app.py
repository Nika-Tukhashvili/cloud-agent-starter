"""Minimal, dependency-free HTTP service for the deploy demo.

Listens on $PORT (Cloud Run / ECS inject this; defaults to 8080) on 0.0.0.0.
Uses only the Python standard library so the container build never fails on a
package download mid-demo. Two routes: '/' (hello) and '/health' (health check).

NOTE: the health route is '/health', NOT '/healthz'. Cloud Run runs on Knative,
whose queue-proxy sidecar reserves the literal path '/healthz' for its own probing,
so a request to '/healthz' is answered at the edge (404) and never reaches this
container. '/healthz' is still accepted here for local use.
"""
import os
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(os.environ.get("PORT", "8080"))


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path in ("/health", "/healthz"):
            self._send(200, "ok")
        else:
            self._send(200, "Hello from cloud-agent-starter sample-app - deployed by Claude Code.")

    def _send(self, code, body):
        self.send_response(code)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.end_headers()
        self.wfile.write(body.encode("utf-8"))

    def log_message(self, *args):  # keep the demo console quiet
        pass


if __name__ == "__main__":
    print(f"sample-app listening on :{PORT}")
    HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
