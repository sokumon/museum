#!/usr/bin/env python3
"""An npm registry that stops at a date.

    python3 lib/npm-before.py 2015-12-31 9901

serves a registry on http://127.0.0.1:9901/ that shows only package versions
published before the given date, and hands out their tarballs itself.

Why: the same as lib/pypi-before.py. A year's own npm resolves dependency
ranges as it did then, and old Node versions, which can't do today's TLS,
reach the registry over plain http on loopback.

Inside a year:  npm install --registry http://127.0.0.1:9901/ ...
"""
import json
import sys
import urllib.parse
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CUTOFF = sys.argv[1]
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 9901
REGISTRY = "https://registry.npmjs.org/"
HERE = "http://127.0.0.1:%d/" % PORT


def fetch(url):
    with urllib.request.urlopen(url, timeout=60) as response:
        return response.read()


def version_key(v):
    return [int(x) if x.isdigit() else 0 for x in v.split("-")[0].split(".")]


class Registry(BaseHTTPRequestHandler):
    def do_GET(self):
        path = self.path.lstrip("/")
        try:
            if path.startswith("tarballs/"):
                # /tarballs/<path on registry.npmjs.org>
                self.send(200, "application/octet-stream", fetch(REGISTRY + path[len("tarballs/"):]))
            else:
                self.send(200, "application/json", self.packument(urllib.parse.unquote(path)))
        except urllib.error.HTTPError as error:
            self.send(error.code, "application/json", b'{"error": "not found"}')

    def packument(self, name):
        """The package's metadata, cut back to versions before the cutoff."""
        doc = json.loads(fetch(REGISTRY + name.replace("/", "%2f")))
        times = doc.get("time", {})
        kept = {v: meta for v, meta in doc.get("versions", {}).items()
                if times.get(v, "9999") < CUTOFF}
        for meta in kept.values():
            tarball = meta.get("dist", {}).get("tarball", "")
            meta["dist"]["tarball"] = tarball.replace(REGISTRY, HERE + "tarballs/").replace(
                "http://registry.npmjs.org/", HERE + "tarballs/")
        doc["versions"] = kept
        doc["time"] = {v: t for v, t in times.items() if v in kept}
        # "latest" as of the cutoff: the highest stable version, but not from a
        # line above today's "latest" (yarn publishes 2.x under its name, yet
        # its "latest" has always been 1.x).
        today = doc.get("dist-tags", {}).get("latest", "")
        cap = version_key(today)[0] if today else None
        stable = [v for v in kept if "-" not in v] or list(kept)
        capped = [v for v in stable if cap is None or version_key(v)[0] <= cap] or stable
        doc["dist-tags"] = {"latest": max(capped, key=version_key)} if capped else {}
        return json.dumps(doc).encode()

    def send(self, code, content_type, body):
        self.send_response(code)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    print("npm before %s on %s" % (CUTOFF, HERE))
    ThreadingHTTPServer(("127.0.0.1", PORT), Registry).serve_forever()
