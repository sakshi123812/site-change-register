"""Optional: run the Site Change Register on your own PC / office network.
GitHub Pages does NOT need this file. Use it only for local testing.

Usage:   python serve.py          (then open the address it prints)
Stop:    Ctrl + C
"""
import http.server
import socket
import socketserver
import webbrowser

PORT = 8000


def lan_ip():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("8.8.8.8", 80))
        return s.getsockname()[0]
    except OSError:
        return "127.0.0.1"
    finally:
        s.close()


class Handler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass  # keep the console quiet


if __name__ == "__main__":
    with socketserver.TCPServer(("", PORT), Handler) as httpd:
        print("Site Change Register is running.")
        print("  On this PC :  http://localhost:%d" % PORT)
        print("  On network :  http://%s:%d" % (lan_ip(), PORT))
        print("Press Ctrl+C to stop.")
        webbrowser.open("http://localhost:%d" % PORT)
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nStopped.")
