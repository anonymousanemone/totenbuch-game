#!/usr/bin/env python3
"""A local, read-only viewer for the repository's Markdown (project-docs/index.html is its page).

    python3 project-docs/serve.py [--port 8766] [--open]

It listens on 127.0.0.1 only, serves files under the repository root and nothing outside it, accepts
GET and HEAD only, and writes nothing. The page renders the Markdown in the browser; this server lists the
files, hands them over (with Range support, which Safari needs for audio), reports a file's modification
time so the page can reload live, and reads the palette out of godot/scripts/ui.gd for the colour patches.
"""
import argparse
import json
import mimetypes
import re
import sys
import threading
import urllib.parse
import urllib.request
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAGE = "project-docs/index.html"
DEFAULT_PORT = 8766
APP = "totenbuch-docs"

DEFAULT_DIR = "project-docs"  # the file list shows this folder only, and not what is inside its subfolders
# What /files/ will hand over. Anything else is refused, whatever its path.
SERVED = {".md", ".txt", ".json", ".csv", ".png", ".jpg", ".jpeg", ".gif", ".webp", ".svg",
          ".wav", ".ogg", ".mp3", ".m4a", ".html", ".css", ".js"}
TYPES = {".md": "text/markdown; charset=utf-8", ".txt": "text/plain; charset=utf-8", ".json": "application/json",
         ".csv": "text/csv; charset=utf-8", ".wav": "audio/wav", ".ogg": "audio/ogg", ".mp3": "audio/mpeg",
         ".m4a": "audio/mp4", ".svg": "image/svg+xml", ".html": "text/html; charset=utf-8",
         ".css": "text/css; charset=utf-8", ".js": "text/javascript; charset=utf-8"}
PALETTE_FILE = "godot/scripts/ui.gd"


def safe_path(relative: str):
    """The file at `relative` (a path under the repository root), or None if it is outside it, hidden,
    not a served kind of file, or not there."""
    try:
        path = (ROOT / urllib.parse.unquote(relative).lstrip("/")).resolve()
        inside = path.relative_to(ROOT)
    except (ValueError, OSError):
        return None
    if any(part.startswith(".") and part not in {".claude"} for part in inside.parts):
        return None
    if ".git" in inside.parts or path.suffix.lower() not in SERVED or not path.is_file():
        return None
    return path


def markdown_files(folder=DEFAULT_DIR):
    """The Markdown files directly in `folder` (a path under the repository root), not those in its
    subfolders: [{path, group, size, mtime}]. A folder outside the root, hidden or missing lists nothing."""
    try:
        base = (ROOT / urllib.parse.unquote(folder).strip("/")).resolve()
        inside = base.relative_to(ROOT)
    except (ValueError, OSError):
        return []
    if not base.is_dir() or ".git" in inside.parts or any(p.startswith(".") and p != ".claude" for p in inside.parts):
        return []
    found = []
    for path in sorted(base.glob("*.md")):
        stat = path.stat()
        found.append({"path": path.relative_to(ROOT).as_posix(), "group": inside.as_posix() if inside.parts else "(repository root)",
                      "size": stat.st_size, "mtime": stat.st_mtime})
    return found


def _number(text: str):
    """A number such as 0.4 or 156.0 / 255.0, or None."""
    try:
        parts = [float(part) for part in text.split("/")]
    except ValueError:
        return None
    return parts[0] if len(parts) == 1 else (parts[0] / parts[1] if len(parts) == 2 and parts[1] else None)


def palette():
    """The colours `const NAME := Color(...)` in ui.gd: {NAME: {"hex": "#rrggbb", "alpha": 1.0, "note": ...}}."""
    colours = {}
    try:
        lines = (ROOT / PALETTE_FILE).read_text(encoding="utf-8").splitlines()
    except OSError:
        return colours
    for line in lines:
        match = re.match(r'const ([A-Z][A-Z0-9_]*)\s*:?=\s*Color\((.*?)\)\s*(?:##\s*(.*))?$', line)
        if not match:
            continue
        name, args, note = match.group(1), match.group(2), match.group(3) or ""
        args = [a.strip() for a in args.split(",")]
        red = green = blue = None
        alpha = 1.0
        if args[0].startswith('"'):
            code = args[0].strip('"').lstrip("#")
            if not re.fullmatch(r"[0-9a-fA-F]{6}([0-9a-fA-F]{2})?", code):
                continue
            red, green, blue = (int(code[i:i + 2], 16) for i in (0, 2, 4))
            if len(code) == 8:
                alpha = int(code[6:8], 16) / 255.0
            if len(args) > 1:
                alpha = _number(args[1]) if _number(args[1]) is not None else alpha
        else:
            values = [_number(a) for a in args]
            if len(values) < 3 or any(v is None for v in values):
                continue
            red, green, blue = (round(max(0.0, min(1.0, v)) * 255) for v in values[:3])
            alpha = values[3] if len(values) > 3 else 1.0
        colours[name] = {"hex": "#%02x%02x%02x" % (red, green, blue), "alpha": round(alpha, 3), "note": note.strip()}
    return colours


class Handler(BaseHTTPRequestHandler):
    server_version = "TotenbuchDocs/1"
    protocol_version = "HTTP/1.1"

    def log_message(self, fmt, *args):
        if "--quiet" not in sys.argv:
            sys.stderr.write("%s %s\n" % (self.command, self.path))

    # ---- helpers
    def _send(self, status, body=b"", content_type="text/plain; charset=utf-8", headers=None, head=False):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        for key, value in (headers or {}).items():
            self.send_header(key, value)
        self.end_headers()
        if not head:
            self.wfile.write(body)

    def _json(self, value, status=200, headers=None, head=False):
        self._send(status, json.dumps(value).encode("utf-8"), "application/json", headers, head)

    def _host_ok(self):
        host = (self.headers.get("Host") or "").rsplit(":", 1)[0].strip("[]").lower()
        return host in {"127.0.0.1", "localhost", "::1"}

    # ---- routes
    def do_HEAD(self):
        self._route(head=True)

    def do_GET(self):
        self._route(head=False)

    def do_POST(self):
        self._send(405, b"Read-only.", headers={"Allow": "GET, HEAD"})

    do_PUT = do_DELETE = do_PATCH = do_POST

    def _route(self, head):
        if not self._host_ok():
            self._send(403, b"Local use only.", head=head)
            return
        url = urllib.parse.urlsplit(self.path)
        query = urllib.parse.parse_qs(url.query)
        route = url.path
        if route == "/":
            self._send(302, b"", headers={"Location": "/" + PAGE}, head=head)
        elif route == "/api/ping":
            # The page opened from disk asks this to learn whether the server is running; it is allowed to.
            self._json({"app": APP, "root": ROOT.name, "page": "/" + PAGE}, headers={"Access-Control-Allow-Origin": "*"}, head=head)
        elif route == "/api/files":
            self._json({"root": ROOT.name, "dir": (query.get("dir") or [DEFAULT_DIR])[0], "files": markdown_files((query.get("dir") or [DEFAULT_DIR])[0])}, head=head)
        elif route == "/api/palette":
            self._json(palette(), head=head)
        elif route == "/api/mtime":
            path = safe_path((query.get("path") or [""])[0])
            self._json({"mtime": path.stat().st_mtime if path else None}, head=head)
        elif route.startswith("/files/"):
            path = safe_path(route[len("/files/"):])
            if path is None:
                self._send(404, b"Not found.", head=head)
            else:
                self._file(path, head)
        elif route == "/" + PAGE:
            self._file(ROOT / PAGE, head)
        else:
            self._send(404, b"Not found.", head=head)

    def _file(self, path, head):
        size = path.stat().st_size
        kind = TYPES.get(path.suffix.lower()) or mimetypes.guess_type(path.name)[0] or "application/octet-stream"
        start, end, status = 0, size - 1, 200
        header = {"Accept-Ranges": "bytes"}
        spec = re.fullmatch(r"bytes=(\d*)-(\d*)", self.headers.get("Range") or "")
        if spec and (spec.group(1) or spec.group(2)) and size:
            if spec.group(1):
                start = int(spec.group(1))
                end = min(int(spec.group(2)), size - 1) if spec.group(2) else size - 1
            else:
                start = max(0, size - int(spec.group(2)))
            if start > end or start >= size:
                self._send(416, b"", kind, {"Content-Range": "bytes */%d" % size}, head)
                return
            status = 206
            header["Content-Range"] = "bytes %d-%d/%d" % (start, end, size)
        with open(path, "rb") as handle:
            handle.seek(start)
            body = handle.read(end - start + 1) if size else b""
        if path.suffix.lower() == ".svg":
            header["Content-Security-Policy"] = "sandbox"
        self._send(status, body, kind, header, head)


def make_server(port):
    return ThreadingHTTPServer(("127.0.0.1", port), Handler)


def already_running(port):
    try:
        with urllib.request.urlopen("http://127.0.0.1:%d/api/ping" % port, timeout=1) as reply:
            return json.load(reply).get("app") == APP
    except (OSError, ValueError):
        return False


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--port", type=int, default=DEFAULT_PORT)
    parser.add_argument("--open", action="store_true", help="open the viewer in the default browser")
    parser.add_argument("--quiet", action="store_true", help="do not log each request")
    args = parser.parse_args()
    address = "http://127.0.0.1:%d/" % args.port
    try:
        server = make_server(args.port)
    except OSError:
        if already_running(args.port):
            print("The docs viewer is already running at %s" % address)
            if args.open:
                webbrowser.open(address)
            return 0
        print("Port %d is in use by something else. Try: python3 project-docs/serve.py --port %d" % (args.port, args.port + 1))
        return 1
    print("Docs viewer for %s\n  %s\nCtrl+C stops it (closing this window does too)." % (ROOT, address))
    if args.open:
        threading.Timer(0.4, webbrowser.open, args=(address,)).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopped.")
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
