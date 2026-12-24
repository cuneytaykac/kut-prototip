import re
s = open("yontu.js", encoding="utf-8").read()
def d(a, b, n=1):
    global s
    assert s.count(a) >= 1, a[:60]; s = s.replace(a, b)
d(" if(a[1]<.055){z-=2.2*(1-a[1]/.055)*guc;ek-=.05}if(yat&&t[1]<1.6&&N(x,t[2]*31,58,9,s+33)>.36){z-=3.6*(1-t[1]/1.6);ek-=.11}return[z,1,ek]};",
  " const cg=N(wx,wy,64,64,s+35);if(a[1]<.05&&cg>.60){z-=1.8*(1-a[1]/.05)*guc;ek-=.05}if(yat&&t[1]<1.5&&N(x,t[2]*31,74,9,s+33)>.54){z-=3.2*(1-t[1]/1.5);ek-=.10}return[z,1,ek]};")
d("+b[0]*.42*guc", "+b[0]*.30*guc"); d("Y1=yuzler(38,501,{ya:.72,egim:.42}),Y2=yuzler(15,611,{ya:.8,egim:.40})", "Y1=yuzler(46,501,{ya:.70,egim:.46}),Y2=yuzler(17,611,{ya:.8,egim:.36})")
open("yontu.js", "w", encoding="utf-8").write(s)
s = open("tas.js", encoding="utf-8").read()
# kül dibi: ince, kırık kenarlı, iki yana dağılır; düz şerit yok
i = s.index("const dibi="); j = s.index("X_=x=>x|0;") + len("X_=x=>x|0;")
s = s[:i] + """const dibi=(t,fx,fy,wl,wr,h,s=1)=>{for(let x=-wl;x<=wr;x++){const u=x<0?-x/wl:x/wr,b=h*Math.pow(1-u,x<0?1.0:1.7)*(.55+.9*N(x,s,19,9,s))*(1-.5*adim(.55,1,u));if(b<.9)continue;for(let j=-2;j<b;j++){const X=fx+x,Y=fy-j|0;if(j<0&&by(X,Y)>.55+j*.2-u*.5)continue;t.koy(X,Y,hash(X>>1,Y>>1,s+3)<.035?P.is:tonla(P.kul,.24+.44*(j+2)/(h+3)+(N(x,j,14,4,s+2)-.5)*.20,X,Y))}}};""" + s[j:]
# A: dip ortalandı, sırt daha sade
s = s.replace("return SX-26+Math.pow(u,1.0)*-2+Math.pow(kis((u-.30)/.70),1.7)*52}", "return SX-6-14*sm(kis(u/.4))+Math.pow(kis((u-.32)/.68),1.6)*56}")
s = s.replace("G=profil([[0,58],[.10,52],[.30,31],[.44,24],[.56,27],[.72,34],[.86,30],[.95,18],[1,4]])", "G=profil([[0,58],[.10,50],[.30,31],[.44,23],[.56,26],[.72,35],[.86,31],[.95,20],[1,7]])")
s = s.replace("kusak(t,14,110,x=>SY-101-(x-60)*.10,17,1);kusak(t,14,110,x=>SY-92+(x-60)*.16,9,4);bez(t,74,SY-99,104,17,{yuk:.22,dal:9,fz:.4,s:2});bez(t,74,SY-92,80,14,{yuk:-.06,dal:8,fz:2.1,s:3});dugum(t,72,SY-95,9,2)",
              "kusak(t,34,92,x=>SY-101-(x-60)*.10,17,1);kusak(t,34,92,x=>SY-91+(x-60)*.18,8,4);bez(t,80,SY-99,104,17,{yuk:.22,dal:9,fz:.4,s:2});bez(t,80,SY-92,80,14,{yuk:-.06,dal:8,fz:2.1,s:3});dugum(t,79,SY-96,9,2)")
s = s.replace("[[70,120,1.9,60,1.3],[92,40,2.2,46,1.1]]", "[[96,34,2.15,70,1.3],[60,150,1.2,40,1.0]]")
# B: sağ boynuz küt ve kısa; bez iki boynuzun önünden kesintisiz geçer
s = s.replace("profil([[0,57],[.16,52],[.36,40],[.58,26],[.74,16],[.80,3]])", "profil([[0,57],[.16,52],[.36,40],[.58,29],[.72,22],[.79,13],[.82,6]])")
s = s.replace("if(u<-.005||u>1)return null;let z=null,yan=0;", "if(u<-.005||u>1)return null;let z=null,yan=0;const son=[1,.815+.02*N(x,3,7,9,47)-Math.max(0,x-104)*.0022];")
s = s.replace("for(let i=0;i<2;i++){const e=(L[i][1](kis(u))", "for(let i=0;i<2;i++){if(u>son[i])continue;const e=(L[i][1](kis(u))")
i = s.index(" // gerilmiş bez"); j = s.index("dibi(t,SX,SY,58,84,10,5)")
s = s[:i] + """ // gerilmiş bez: sol boynuzdan sağ boynuza tek parça; boynuzlara iki kat sarılı, arada sarkar
 kusak(t,22,64,x=>SY-132+(x-40)*.05,9,2);kusak(t,86,128,x=>SY-131-(x-110)*.06,9,5);
 const son=x=>{const u=kis((x-46)/(104-46))*2-1;return SY-123+15*(1-u*u)},V=[];for(let x=22;x<=126;x++){let v=0;for(let q=0;q<4&&!v;q++)v=t.dolu(x,SY-126+q*3)?1:0;V[x]=v||(x>46&&x<104)?1:0}
 for(let x=22;x<=126;x++){if(!V[x])continue;const b=son(x),u=(x-75)/52,kal=12+5*(1-Math.min(1,u*u*3));for(let j=0;j<kal;j++){const kv=Math.sin(j*.85+u*3.2)*.13+Math.sin(x*.20+j*.3)*.06;t.koy(x,b+j|0,tonla(P.al,.55-(j/kal-.3)*.42+kv-Math.max(0,Math.abs(u)-.7)*.8,x,b+j|0))}}
 bez(t,118,SY-120,92,15,{yuk:.16,dal:9,fz:.9,s:4});bez(t,118,SY-112,66,12,{yuk:-.12,dal:7,fz:2.6,s:5});dugum(t,116,SY-117,8,3);""" + s[j:]
# C: direğin dibi yığının içinde; taşlar alttan üste, oturmuş
s = s.replace("const z=at(x,y);if(z===null)return null;const px=x-X,py=SY-y;", "const z=at(x,y);if(z===null||y>SY-18)return null;const px=x-X,py=SY-y;")
i = s.index(" const S=[];for(let k=0;k<5;k++)"); j = s.index(" for(const[cx,cy,a,b,s]of S)")
s = s[:i] + " const S=[];for(let k=0;k<5;k++){const n=[5,5,4,3,2][k],w=[50,42,31,20,9][k],ka=[15,14,12,10,8][k];for(let i=0;i<n;i++){const u=n>1?i/(n-1)*2-1:0;S.push([X+3+u*w+r(-2,2),SY-7-[0,13,25,36,45][k]+r(-1.5,1.5)+Math.abs(u)*3,ka*r(.95,1.3),r(9,11)*(1-k*.06),(r(1,900)|0)+k])}}S.sort((a,b)=>a[1]-b[1]);\n" + s[j:]
open("tas.js", "w", encoding="utf-8").write(s)
