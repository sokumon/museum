#!/usr/bin/env python3
"""A PyPI that stops at a date.

    python3 lib/pypi-before.py 2015-12-31 9900

serves a package index on http://127.0.0.1:9900/simple/ that lists only files
uploaded to PyPI before the given date, and hands out those files itself.

Why: a year's own pip should resolve its own dependencies, as it did then.
Two things get in the way today: unpinned requirements would pick up versions
from later years, and old Pythons (no TLS SNI) can't reach pypi.org at all.
This index answers both, over plain http on loopback, using the host's TLS.

Inside a year:  pip install --index-url http://127.0.0.1:9900/simple/ ...
"""
import html
import json
import sys
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CUTOFF = sys.argv[1]
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 9900


def fetch(url):
    with urllib.request.urlopen(url, timeout=60) as response:
        return response.read()


class Index(BaseHTTPRequestHandler):
    def do_GET(self):
        parts = self.path.strip("/").split("/")
        try:
            if parts == ["simple"]:
                # Old pips fetch the index root first; an empty page will do.
                self.send(200, "text/html", b"<html><body></body></html>")
            elif parts[0] == "simple" and len(parts) == 2:
                self.send(200, "text/html", self.listing(parts[1]))
            elif parts[0] == "files":
                # /files/<path on files.pythonhosted.org>
                body = fetch("https://files.pythonhosted.org/" + "/".join(parts[1:]))
                self.send(200, "application/octet-stream", body)
            else:
                self.send(404, "text/plain", b"not found")
        except urllib.error.HTTPError as error:
            self.send(error.code, "text/plain", str(error).encode())

    def listing(self, name):
        """Links to every file of <name> uploaded before the cutoff."""
        releases = json.loads(fetch("https://pypi.org/pypi/%s/json" % name))["releases"]
        links = []
        for files in releases.values():
            for f in files:
                if f["upload_time"] < CUTOFF:
                    path = f["url"].split("files.pythonhosted.org/", 1)[1]
                    # pip 9+ skips files whose Python requirement doesn't match,
                    # as PyPI's own index tells it to.
                    requires = f.get("requires_python") or ""
                    attr = ' data-requires-python="%s"' % html.escape(requires) if requires else ""
                    links.append('<a href="/files/%s#sha256=%s"%s>%s</a><br>'
                                 % (path, f["digests"]["sha256"], attr, f["filename"]))
        return ("<html><body>%s</body></html>" % "\n".join(links)).encode()

    def send(self, code, content_type, body):
        self.send_response(code)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    print("PyPI before %s on http://127.0.0.1:%d/simple/" % (CUTOFF, PORT))
    ThreadingHTTPServer(("127.0.0.1", PORT), Index).serve_forever()
