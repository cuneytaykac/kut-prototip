# mp4 -> kareler, parça parça aynı anda. python -I kare_al.py video cikti [port] ; sayfa: /?a=0&b=60
import http.server,os,sys,urllib.parse
V=os.path.abspath(sys.argv[1]);O=os.path.abspath(sys.argv[2]);P=int(sys.argv[3]);os.makedirs(O,exist_ok=True)
PAGE=b"""<!doctype html><meta charset=utf-8><video id=v muted playsinline width=320></video><canvas id=c></canvas><script>
(async()=>{const q=new URLSearchParams(location.search),A=+q.get('a'),B=+q.get('b'),f=24;const v=document.getElementById('v');v.src=URL.createObjectURL(await (await fetch('/v.mp4')).blob());await new Promise(r=>v.onloadeddata=r);
const c=document.getElementById('c');c.width=v.videoWidth;c.height=v.videoHeight;const x=c.getContext('2d');
for(let i=A;i<B;i++){const t=(i+.5)/f;if(t>=v.duration)break;await new Promise(r=>{v.onseeked=r;v.currentTime=t});x.drawImage(v,0,0);const p=await new Promise(r=>c.toBlob(r,'image/png'));await fetch('/save?i='+i,{method:'POST',body:p})}
await fetch('/save?i=-1',{method:'POST',body:'x'});document.title='bitti'})()</script>"""
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        p=s.path.split('?')[0]
        if p=='/': b,t=PAGE,'text/html'
        elif p=='/v.mp4': b,t=open(V,'rb').read(),'video/mp4'
        else: s.send_error(404); return
        s.send_response(200);s.send_header('Content-Type',t);s.send_header('Content-Length',str(len(b)));s.end_headers();s.wfile.write(b)
    def do_POST(s):
        i=int(urllib.parse.parse_qs(urllib.parse.urlparse(s.path).query)['i'][0]);b=s.rfile.read(int(s.headers['Content-Length']))
        if i>=0: open(f"{O}/{i:03d}.png",'wb').write(b)
        s.send_response(200);s.send_header('Content-Length','0');s.end_headers()
    def log_message(s,*a): pass
http.server.ThreadingHTTPServer(('127.0.0.1',P),H).serve_forever()
