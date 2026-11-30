"""Serve this folder on the local machine and open the game in the browser. Close the window or press Ctrl-C to stop."""

from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import webbrowser

HOST = "127.0.0.1"
FOLDER = Path(__file__).resolve().parent


class Quiet(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def main():
    handler = partial(Quiet, directory=str(FOLDER))
    try:
        server = ThreadingHTTPServer((HOST, 8000), handler)
    except OSError:
        server = ThreadingHTTPServer((HOST, 0), handler)
    url = f"http://{HOST}:{server.server_address[1]}/"
    print(f"Totenbuch is running at {url}\nKeep this window open while you play. Close it, or press Ctrl-C, to stop.", flush=True)
    webbrowser.open(url)
    with server:
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
