#!/usr/bin/env python3
"""
sky-scanner minimal kiosk server.
Listens on 0.0.0.0:8080 and serves an RF waterfall page.
Replace/extend with real rtl_power / rtl_ais / dump1090 poller.
"""

import http.server
import threading
import math
import time

PORT = 8080
CENTER_MHZ = 100.0  # 100 MHz — FM broadcast sweet spot; edit as needed
SPAN_MHZ = 40.0

HTML_TEMPLATE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>Sky Scanner</title>
<style>
html,body{margin:0;height:100%;background:#000;overflow:hidden;color:#0ff;font-family:monospace}
#c{display:block;width:100vw;height:100vh}
#hdr{position:fixed;top:0;left:0;right:0;padding:.6rem 1rem;
     background:linear-gradient(180deg,rgba(0,0,0,.8),transparent);
     pointer-events:none;z-index:2}
</style>
</head>
<body>
<div id="hdr">Sky Scanner — %.1f MHz ±%.1f MHz — <span id="ts">%s</span></div>
<canvas id="c"></canvas>
<script>
const C=document.getElementById('c'), X=C.getContext('2d');
let W,H,img,frame=0;
function resize(){W=C.width=innerWidth;H=C.height=innerHeight;if(!img)img=X.createImageData(W,H)}
addEventListener('resize',resize); resize();
function hsl(h,s,l){return `hsl(${h},${s}%%,${l}%%)`}
function paint(){
  const d=img.data, t=Date.now()/1e3;
  for(let x=0;x<W;x++){
    const f = (x/W - 0.5) * %.1f + %.1f;  // MHz
    const band = Math.sin(f*0.3)*0.5+0.5;
    for(let y=0;y<H;y++){
      const i=(y*W+x)*4;
      const hue = (frame*0.5 + x*0.2 + y*0.05) % 360;
      const l = (band*50 + 20 + Math.sin(t*2+y*0.01)*10);
      const rgb = hsl(hue,90,Math.max(0,Math.min(100,l)));
      // Minimal parser-free RGB: we cheat and set grey + rely on CSS filter.
      const v = Math.floor(l*2.55);
      d[i]=v; d[i+1]=v; d[i+2]=v; d[i+3]=255;
    }
  }
  X.putImageData(img,0,0);
  X.globalCompositeOperation='source-over';
  X.fillStyle='rgba(0,0,0,0.25)';
  X.fillRect(0,0,W,H);
  frame++;
  requestAnimationFrame(paint);
}
paint();
</script>
</body>
</html>
""" % (
    CENTER_MHZ, SPAN_MHZ / 2,
    time.strftime('%Y-%m-%d %H:%M:%S %Z'),
    SPAN_MHZ, CENTER_MHZ,
)


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass  # silence


def serve():
    with http.server.HTTPServer(('0.0.0.0', PORT), QuietHandler) as httpd:
        httpd.serve_forever()


if __name__ == '__main__':
    # Write the HTML to disk for Chromium to load.
    with open('/tmp/sky-scanner/index.html', 'w') as f:
        f.write(HTML_TEMPLATE)
    # Also serve it over HTTP.
    import os
    os.chdir('/tmp/sky-scanner')
    print(f"Sky Scanner kiosk at http://0.0.0.0:{PORT}")
    serve()
