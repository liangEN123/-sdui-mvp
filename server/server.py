#!/usr/bin/env python3
"""SDUI 演示服务器：把 Resources 目录下的配置通过 HTTP 暴露出来。

用法：
    python3 server/server.py

然后在手机 App 里粘贴：
    http://<电脑局域网IP>:8000/DemoHome.json

要求手机和电脑连同一个 WiFi。
"""
import http.server
import os
import socketserver

PORT = 8000
RESOURCE_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Resources")


class CORSRequestHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=RESOURCE_DIR, **kwargs)

    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        super().end_headers()

    def log_message(self, fmt, *args):
        print("[request] %s" % (fmt % args))


if __name__ == "__main__":
    with socketserver.TCPServer(("0.0.0.0", PORT), CORSRequestHandler) as httpd:
        print("SDUI 演示服务器已启动，端口 %d" % PORT)
        print("本机访问:   http://localhost:%d/DemoHome.json" % PORT)
        print("手机访问:   http://<电脑局域网IP>:%d/DemoHome.json" % PORT)
        httpd.serve_forever()
