#!/bin/sh
set -eu
cd "$(dirname "$0")"

exec python3 -u - <<'PY'
from errno import EADDRINUSE
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

host, port = "127.0.0.1", 8000
print("Opening web server...")
try:
    server = ThreadingHTTPServer((host, port), SimpleHTTPRequestHandler)
except OSError as error:
    if error.errno == EADDRINUSE:
        raise SystemExit(f"Port {port} is already in use.") from None
    raise SystemExit(f"Could not open web server: {error.strerror}") from None

with server:
    print(f"\nGo to http://{host}:{port}/ in your browser to play.")
    print("Press Ctrl+C to stop the server.\n")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
PY
