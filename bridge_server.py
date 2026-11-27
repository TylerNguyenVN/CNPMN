#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
=============================================================================
CẦU NỐI TRUYỀN THÔNG TỰ ĐỘNG THỜI GIAN THỰC GIỮA WEB VÀ SIMULIDE
- Web Server phục vụ mo_phong_bai_xe.html
- Tạo cổng ảo PTY cho SimulIDE SerialPort (/dev/ttys00X)
- Tiếp nhận API /api/cmd?char=I|O|R từ Web khi quét xong biển số
=============================================================================
"""

import sys
import os
import urllib.parse
from http.server import HTTPServer, SimpleHTTPRequestHandler
import threading

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8000

pty_master = None
pty_slave_name = None

try:
    import pty
    pty_master, slave = pty.openpty()
    pty_slave_name = os.ttyname(slave)
except Exception as e:
    pty_master = None
    pty_slave_name = None

class SimulIDEBridgeHandler(SimpleHTTPRequestHandler):
    def do_GET(self):
        parsed = urllib.parse.urlparse(self.path)
        if parsed.path == '/api/cmd':
            params = urllib.parse.parse_qs(parsed.query)
            cmd_char = params.get('char', [''])[0]
            if cmd_char and pty_master is not None:
                try:
                    os.write(pty_master, cmd_char.encode('ascii'))
                    print(f"\n⚡ [WEB -> SIMULIDE] Đã truyền lệnh '{cmd_char}' vào cổng {pty_slave_name}")
                except Exception as err:
                    print(f"❌ [LỖI TRUYỀN PTY] {err}")
            
            self.send_response(200)
            self.send_header('Content-Type', 'text/plain; charset=utf-8')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            self.wfile.write(b'OK')
            return
        elif parsed.path == '/api/status':
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            resp = f'{{"port": "{pty_slave_name or ""}", "active": true}}'
            self.wfile.write(resp.encode('utf-8'))
            return
        
        super().do_GET()

    def log_message(self, format, *args):
        # Chỉ log API gọi lệnh để terminal không bị ngập log file tĩnh
        if len(args) > 0 and '/api/' in str(args[0]):
            sys.stderr.write(f"[HTTP API] {args[0]} - {args[1]}\n")

def read_from_simulide():
    if pty_master is None:
        return
    while True:
        try:
            data = os.read(pty_master, 1024)
            if data:
                text = data.decode('ascii', errors='ignore').strip()
                if text:
                    print(f"📨 [SIMULIDE -> WEB] {text}")
        except Exception:
            break

if __name__ == '__main__':
    print("=" * 70)
    print("  🚀 CẦU NỐI TRUYỀN THÔNG WEB AI ⟷ SIMULIDE 8051 (AUTO REAL-TIME)")
    print("=" * 70)
    print(f"🌐 Web Server: http://localhost:{PORT}/mo_phong_bai_xe.html")
    if pty_slave_name:
        print(f"🔌 CỔNG NỐI SIMULIDE: {pty_slave_name}")
        print(f"💡 HƯỚNG DẪN: Trong SimulIDE, click linh kiện 'SERIAL PORT',")
        print(f"   nhập ô Port: {pty_slave_name} và bấm nút 'Open' (Baud: 9600)")
        print("   -> Khi Web quét xong biển số, lệnh sẽ tự động bắn vào SimulIDE!")
    else:
        print("ℹ️ Chế độ WebSerial trực tiếp qua cổng COM.")
    print("=" * 70)

    if pty_master is not None:
        t = threading.Thread(target=read_from_simulide, daemon=True)
        t.start()

    server = HTTPServer(('0.0.0.0', PORT), SimulIDEBridgeHandler)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\n🛑 Đã dừng máy chủ cầu nối.")
