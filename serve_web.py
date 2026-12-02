import http.server
import socketserver
import os

PORT = 8080
DIRECTORY = os.path.abspath('build/web')

class SPAHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)
        
    def do_GET(self):
        # Serve index.html for SPA routes if path doesn't exist as a static file
        local_path = self.translate_path(self.path)
        if not os.path.exists(local_path) and '.' not in self.path.split('/')[-1]:
            self.path = '/index.html'
        return super().do_GET()

socketserver.TCPServer.allow_reuse_address = True
print(f"Serving {DIRECTORY} at http://localhost:{PORT}")
with socketserver.TCPServer(("", PORT), SPAHandler) as httpd:
    httpd.serve_forever()
