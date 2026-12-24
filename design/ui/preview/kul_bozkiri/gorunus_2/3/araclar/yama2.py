s = open("yontu.js", encoding="utf-8").read()
def d(a, b):
    global s
    assert s.count(a) == 1, (s.count(a), a[:70]); s = s.replace(a, b)
# her şey 2048 x 1024'te dikişsiz döner: zemin karosu ile nesneler aynı kayadan
d("const{N,F}=karo(0,0);", "const PW=2048,PH=1024,{N,F}=karo(PW,PH);")
i = s.index("const yuzler="); j = s.index("// tabaka:")
s = s[:i] + """const yuzler=(g,s,{ya=1,egim=.34}={})=>{const nx=Math.round(PW/g),ny=Math.round(PH/(g*ya)),gx=PW/nx,gy=PH/ny;return(x,y)=>{const X=x/gx,Y=y/gy,ci=Math.floor(X),cj=Math.floor(Y);let a=9e9,b=9e9,ku=0,kv=0,qx=0,qy=0;for(let j=-1;j<=1;j++)for(let i=-1;i<=1;i++){const u=mod(ci+i,nx),v=mod(cj+j,ny),px=ci+i+.15+.7*hash(u,v,s),py=cj+j+.15+.7*hash(u,v,s+1),d=(X-px)**2+(Y-py)**2;if(d<a){b=a;a=d;ku=u;kv=v;qx=px;qy=py}else if(d<b)b=d}
 const kx=(hash(ku,kv,s+2)-.5)*2*egim,ky=(hash(ku,kv,s+3)-.5)*2*egim;return[(X-qx)*gx*kx+(Y-qy)*gy*ky+(hash(ku,kv,s+4)-.5)*g*.10,Math.sqrt(b)-Math.sqrt(a),hash(ku,kv,s+5)]}};
""" + s[j:]
d("const KAL=[26,11,34,17,9,41,14,23,30,12]", "const KAL=[26,11,34,17,9,41,14,23,30,12,39]")
d("const n=Math.floor((y+s*37)/TOP)*10+i;", "const n=mod(Math.floor((y+s*37)/TOP),PH/TOP)*20+i;")
d("Math.min(q,KAL[i]-q),n,q/KAL[i]]", "Math.min(q,KAL[i]-q),n,q/KAL[i],i]")
d("module.exports={", "const BUY=yuzler(170,711,{ya:.62,egim:.50});module.exports={BUY,PW,PH,")
open("yontu.js", "w", encoding="utf-8").write(s)
