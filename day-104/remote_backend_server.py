import os, sys, json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

STORE_DIR = sys.argv[1]
PORT = int(sys.argv[2])
STATE_FILE = os.path.join(STORE_DIR, "remote-terraform.tfstate")
LOCK_FILE = os.path.join(STORE_DIR, "remote-terraform.tfstate.lock")

class BackendHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if os.path.exists(STATE_FILE):
            with open(STATE_FILE, "rb") as f:
                data = f.read()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(data)
        else:
            self.send_response(204)
            self.end_headers()

    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        body = self.rfile.read(length)
        with open(STATE_FILE, "wb") as f:
            f.write(body)
        self.send_response(200)
        self.end_headers()

    def handle_CUSTOM(self):
        length = int(self.headers.get("Content-Length", 0))
        body = self.rfile.read(length)
        if self.command == "LOCK":
            if os.path.exists(LOCK_FILE):
                with open(LOCK_FILE, "rb") as f:
                    existing = f.read()
                self.send_response(423)
                self.send_header("Content-Type", "application/json")
                self.end_headers()
                self.wfile.write(existing)
            else:
                with open(LOCK_FILE, "wb") as f:
                    f.write(body)
                self.send_response(200)
                self.end_headers()
        elif self.command == "UNLOCK":
            if os.path.exists(LOCK_FILE):
                os.remove(LOCK_FILE)
            self.send_response(200)
            self.end_headers()
        else:
            self.send_response(405)
            self.end_headers()

    def __getattr__(self, name):
        if name in ("do_LOCK", "do_UNLOCK"):
            return self.handle_CUSTOM
        raise AttributeError(name)

    def log_message(self, format, *args):
        pass

if __name__ == "__main__":
    os.makedirs(STORE_DIR, exist_ok=True)
    ThreadingHTTPServer(("127.0.0.1", PORT), BackendHandler).serve_forever()
