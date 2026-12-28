# mp4 -> wav (tarayıcının çözücüsüyle). python -I ses_al.py kaynak çıktı port
import sys,os,http.server
K,C,P=sys.argv[1],sys.argv[2],int(sys.argv[3]); L=sorted(f for f in os.listdir(K) if f.endswith(".mp4"))
H="""<script>(async()=>{for(const f of %s){let m='';try{const b=await(await fetch('/v/'+f)).arrayBuffer();const a=await new OfflineAudioContext(1,48000,48000).decodeAudioData(b);const n=a.length,o=new Int16Array(n);const c=[...Array(a.numberOfChannels).keys()].map(i=>a.getChannelData(i));for(let i=0;i<n;i++){let s=0;for(const x of c)s+=x[i];o[i]=Math.max(-1,Math.min(1,s/c.length))*32767}await fetch('/w/'+f,{method:'POST',body:o.buffer})}catch(e){await fetch('/w/'+f+'.hata',{method:'POST',body:String(e)})}}await fetch('/w/bitti',{method:'POST',body:'1'})})()</script>"""%L
class S(http.server.BaseHTTPRequestHandler):
    def log_message(s,*a): pass
    def do_GET(s):
        n=s.path[3:]; d=open(os.path.join(K,n),"rb").read() if n in L else H.encode(); s.send_response(200); s.send_header("Content-Type","video/mp4" if n in L else "text/html"); s.send_header("Content-Length",str(len(d))); s.end_headers(); s.wfile.write(d)
    def do_POST(s):
        n=os.path.basename(s.path); d=s.rfile.read(int(s.headers["Content-Length"])); open(os.path.join(C,n+".pcm"),"wb").write(d); s.send_response(200); s.send_header("Content-Length","0"); s.end_headers()
http.server.ThreadingHTTPServer(("127.0.0.1",P),S).serve_forever()
