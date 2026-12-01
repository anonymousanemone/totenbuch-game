#!/usr/bin/env python3
"""Web release for the playtest agent: export it, then serve it and keep its traces.

  python3 tools/playtest_agent_web.py export [--godot PATH]   # a fresh review web build, outside the repository
  python3 tools/playtest_agent_web.py serve [--port N]         # serve it on 127.0.0.1 (default 8765)

`export` runs tools/export_review_web.py into $TMPDIR/totenbuch-playtest-web, replacing the previous build there.
`serve` serves that build unchanged except for one script added to index.html: when the game hands over a trace
(Download trace on the title page, or Download playtrace on the finish screen), the script posts it back here
instead of downloading it, and the server saves it as
project-docs/telemetry/playtraces/playtest-agent-trace-<run id>.jsonl (never overwriting one).
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

ROOT = Path(__file__).resolve().parents[1]
WORK = Path(os.environ.get("TMPDIR") or tempfile.gettempdir()) / "totenbuch-playtest-web"
BUILD = WORK / "totenbuch-review-web"
TRACES = ROOT / "project-docs" / "telemetry" / "playtraces"
TRACE_NAME = re.compile(r"^totenbuch-trace-([A-Za-z0-9_-]{1,80})\.jsonl$")
ENDPOINT = "/playtest-agent-trace"

# Godot's download_buffer makes a Blob URL and clicks a hidden <a download>; keep the Blob and post it here.
HOOK = """<script>
(function () {
  const blobs = new Map();
  const create = URL.createObjectURL.bind(URL);
  URL.createObjectURL = function (b) { const u = create(b); if (b instanceof Blob) blobs.set(u, b); return u; };
  const click = HTMLAnchorElement.prototype.click;
  HTMLAnchorElement.prototype.click = function () {
    const blob = blobs.get(this.href);
    if (blob && /^totenbuch-trace-.*\\.jsonl$/.test(this.download || "")) {
      fetch("%s?name=" + encodeURIComponent(this.download), {method: "POST", body: blob});
      return;
    }
    return click.call(this);
  };
})();
</script>
""" % ENDPOINT


class Handler(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        if urlparse(self.path).path not in ("/", "/index.html"):
            return super().do_GET()
        page = (BUILD / "index.html").read_text(encoding="utf-8").replace("</head>", HOOK + "</head>", 1)
        body = page.encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        url = urlparse(self.path)
        match = TRACE_NAME.match(parse_qs(url.query).get("name", [""])[0])
        if url.path != ENDPOINT or not match:
            return self.send_error(404)
        data = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        TRACES.mkdir(parents=True, exist_ok=True)
        target = TRACES / f"playtest-agent-trace-{match.group(1)}.jsonl"
        try:
            with open(target, "xb") as f:
                f.write(data)
        except FileExistsError:
            return self.send_error(409, "trace already saved")
        print(f"PLAYTEST_AGENT_TRACE saved {target} ({len(data)} bytes)", flush=True)
        self.send_response(204)
        self.end_headers()


def export(godot):
    if WORK.exists():
        shutil.rmtree(WORK)
    command = [sys.executable, str(ROOT / "tools" / "export_review_web.py"), "--target", "web", "--out", str(WORK)]
    if godot:
        command += ["--godot", godot]
    raise SystemExit(subprocess.run(command).returncode)


def serve(port):
    if not (BUILD / "index.html").exists():
        raise SystemExit(f"No build at {BUILD}; run `python3 tools/playtest_agent_web.py export` first.")
    server = ThreadingHTTPServer(("127.0.0.1", port), partial(Handler, directory=str(BUILD)))
    print(f"Serving {BUILD} at http://127.0.0.1:{port}/ ; traces go to {TRACES}", flush=True)
    with server:
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=["export", "serve"])
    parser.add_argument("--godot", help="Path to the Godot executable (export)")
    parser.add_argument("--port", type=int, default=8765, help="Port to serve on (serve)")
    args = parser.parse_args()
    if args.command == "export":
        export(args.godot)
    else:
        serve(args.port)


if __name__ == "__main__":
    main()
