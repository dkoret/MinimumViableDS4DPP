from http.server import BaseHTTPRequestHandler, HTTPServer
import os

ROOT = "/data"


class H(BaseHTTPRequestHandler):
    def _file(self):
        rel = self.path.split("?", 1)[0].lstrip("/")
        if not rel:
            rel = "battery-passport-full.json"
        fp = os.path.normpath(os.path.join(ROOT, rel))
        if not fp.startswith(ROOT):
            return None
        return fp

    def do_GET(self):
        fp = self._file()
        if not fp or not os.path.isfile(fp):
            self.send_error(404)
            return
        data = open(fp, "rb").read()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_PUT(self):
        fp = self._file()
        if not fp:
            self.send_error(400)
            return
        n = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(n)
        os.makedirs(os.path.dirname(fp), exist_ok=True)
        open(fp, "wb").write(body)
        self.send_response(204)
        self.end_headers()

    def do_POST(self):
        self.do_PUT()


if __name__ == "__main__":
    os.makedirs(ROOT, exist_ok=True)
    HTTPServer(("0.0.0.0", 8080), H).serve_forever()