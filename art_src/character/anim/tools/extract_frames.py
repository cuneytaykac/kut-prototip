import http.server,os,sys,urllib.parse
# kullanım: python extract_frames.py video.mp4 cikti_klasoru [port]; sonra tarayıcıda http://127.0.0.1:port/ aç, 'bitti' yazınca durdur
V=os.path.abspath(sys.argv[1]); O=os.path.abspath(sys.argv[2]); PORT=int(sys.argv[3]) if len(sys.argv)>3 else 8791; os.makedirs(O,exist_ok=True)
PAGE=b"""<!doctype html><meta charset=utf-8><body style='background:#36423E;color:#eee;font:16px sans-serif'><div id=s>hazir</div><video id=v muted playsinline width=480></video><canvas id=c></canvas><script>
async function go(fps){const b=await (await fetch('/v.mp4')).blob();const v=document.getElementById('v');v.src=URL.createObjectURL(b);await new Promise(r=>v.onloadeddata=r);
const c=document.getElementById('c');c.width=v.videoWidth;c.height=v.videoHeight;const x=c.getContext('2d');const n=Math.floor(v.duration*fps+1e-3);let i=0;
for(;i<n;i++){const t=(i+.5)/fps;if(t>=v.duration)break;await new Promise(r=>{v.onseeked=r;v.currentTime=t});x.drawImage(v,0,0);const p=await new Promise(r=>c.toBlob(r,'image/png'));await fetch('/save?i='+i,{method:'POST',body:p});document.getElementById('s').textContent=i}
document.getElementById('s').textContent='bitti '+i+' sure '+v.duration+' '+c.width+'x'+c.height}go(24)</script>"""
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        p=s.path.split('?')[0]
        if p=='/': b,t=PAGE,'text/html'
        elif p=='/v.mp4': b,t=open(V,'rb').read(),'video/mp4'
        else: s.send_error(404); return
        s.send_response(200); s.send_header('Content-Type',t); s.send_header('Content-Length',str(len(b))); s.end_headers(); s.wfile.write(b)
    def do_POST(s):
        i=int(urllib.parse.parse_qs(urllib.parse.urlparse(s.path).query)['i'][0]); b=s.rfile.read(int(s.headers['Content-Length']))
        open(f"{O}/{i:03d}.png",'wb').write(b); s.send_response(200); s.send_header('Content-Length','0'); s.end_headers()
    def log_message(s,*a): pass
http.server.ThreadingHTTPServer(('127.0.0.1',PORT),H).serve_forever()
