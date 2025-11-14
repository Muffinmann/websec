from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs
import os.path

current_folder = os.path.dirname(os.path.abspath(__file__))

image_folder = os.path.join(current_folder, "var/www/images")

class SimpleHander(BaseHTTPRequestHandler):
    def do_GET(self):
        # Parse the URL path and query parameters from the full request pth. urlparse splits the URL into parts (path, query string, etc.)
        parsed = urlparse(self.path)

        # Only handle requests where the path is "/loadImage"
        if parsed.path == "/loadImage":
            # parse_qs extracts query parameters as a dictionary:
            # {'filename': ['001.png']}
            query = parse_qs(parsed.query)

            # Get the first value of filename parameter or None if not present.
            filename = query.get("filename", [None])[0]
            print(f"file name: {filename}", "../" in filename)
            if "../" in filename:
                self.send_response(400)
                self.end_headers()
                self.wfile.write(b"Invalid path pattern")
                return

            if filename:
                target_path = os.path.join(image_folder, filename)
                print(f"Resolved path: {os.path.abspath(target_path)}\n")
                print("target path: %s"%target_path)

                try:
                    with open(target_path, "rb") as f:
                        # Read all bytes from the file
                        content = f.read()

                    self.send_response(200)
                    self.send_header("Content-Type", "application/octet-stream")
                    self.end_headers()

                    # Send the file content back to the client
                    self.wfile.write(content)
                except FileNotFoundError:
                    self.send_response(404)
                    self.end_headers()
                    self.wfile.write(b"File not found")
        else:
            self.send_response(404)
            self.end_headers()
            self.wfile.write(b"Unknown path")

if __name__ == "__main__":
    server = HTTPServer(("localhost", 8080), SimpleHander)
    print("Serving on http://localhost:8080")
    server.serve_forever()
