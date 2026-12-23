import http.server, os, sys, urllib.parse
KOK=sys.argv[1]; CIKTI=sys.argv[2]; os.makedirs(CIKTI,exist_ok=True)
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(s,*a,**k): super().__init__(*a,directory=KOK,**k)
    def do_POST(s):
        u=urllib.parse.urlparse(s.path); q=urllib.parse.parse_qs(u.query)
        n=int(s.headers.get('Content-Length',0)); b=s.rfile.read(n)
        if u.path=='/kare': ad='k%04d.png'%int(q['i'][0])
        elif u.path=='/resim': ad=os.path.basename(q['ad'][0])+'.png'
        else: ad='bitti.txt'
        open(os.path.join(CIKTI,ad),'wb').write(b)
        s.send_response(200); s.end_headers(); s.wfile.write(b'ok')
    def log_message(s,*a): pass
http.server.ThreadingHTTPServer(('127.0.0.1',8796),H).serve_forever()
