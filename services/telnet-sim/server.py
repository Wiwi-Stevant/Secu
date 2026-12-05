import socketserver


class LoginHandler(socketserver.StreamRequestHandler):
    def handle(self):
        self.wfile.write(b"CTF host B - simulated plaintext login\r\nlogin: ")
        username = self.rfile.readline(128).strip()
        self.wfile.write(b"Password: ")
        password = self.rfile.readline(128).strip()

        if username == b"seed" and password == b"dees":
            self.wfile.write(b"\r\nLogin accepted (simulation only; no shell).\r\n")
        else:
            self.wfile.write(b"\r\nLogin incorrect.\r\n")


class ReusableTCPServer(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


with ReusableTCPServer(("0.0.0.0", 23), LoginHandler) as server:
    server.serve_forever()
