// Kül Bozkırı, ikinci görünüş: çizim kitaplığı. Bağımlılık yok, kredi yok; her şey kodla çizilir. 1 piksel = 1080p'de 1 piksel.
// kullanıcı aynı bilgisayarda oynuyor: her çizim düşük öncelikle
require('os').setPriority(19);
const fs=require('fs'),zlib=require('zlib'),path=require('path');
const kis=(v,a=0,b=1)=>v<a?a:v>b?b:v,sm=t=>t*t*(3-2*t),adim=(a,b,v)=>sm(kis((v-a)/(b-a))),kar=(a,b,t)=>a+(b-a)*t,mod=(a,n)=>((a%n)+n)%n;
const hash=(x,y,s=0)=>{let h=Math.imul(x|0,374761393)+Math.imul(y|0,668265263)+Math.imul(s|0,2147483629)|0;h=Math.imul(h^h>>>13,1274126177);h=Math.imul(h^h>>>15,2246822519);return((h^h>>>16)>>>0)/4294967296};
const rng=s=>{let i=0;return(a=1,b)=>{const r=hash(++i,s*31+7,s);return b===undefined?r*a:a+r*(b-a)}};
// nx, ny: dönme sayısı (kafes gözü); 0 = o yönde dönmez
const pn=(x,y,nx,ny,s)=>{const xi=Math.floor(x),yi=Math.floor(y),u=sm(x-xi),v=sm(y-yi),X=i=>nx?mod(i,nx):i,Y=i=>ny?mod(i,ny):i;const a=hash(X(xi),Y(yi),s),b=hash(X(xi+1),Y(yi),s),c=hash(X(xi),Y(yi+1),s),d=hash(X(xi+1),Y(yi+1),s);return a+(b-a)*u+(c-a)*v+(a-b-c+d)*u*v};
// W x H'lik karoda dikişsiz gürültü: N(x,y,gözEni,gözBoyu,tohum); F: çok katlı
const karo=(W,H)=>{const N=(x,y,sx,sy,s)=>{const nx=W?Math.max(1,Math.round(W/sx)):0,ny=H?Math.max(1,Math.round(H/sy)):0;return pn(W?x*nx/W:x/sx,H?y*ny/H:y/sy,nx,ny,s)};const F=(x,y,sx,sy,s,o=3)=>{let a=.5,t=0,n=0;for(let i=0;i<o;i++){t+=a*N(x,y,sx/2**i,sy/2**i,s+i*17);n+=a;a*=.5}return t/n};return{N,F}};
const hex=h=>[1,3,5].map(i=>parseInt(h.slice(i,i+2),16)),RR=(...a)=>a.flat().map(hex),karis=(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t];
const B8=[0,32,8,40,2,34,10,42,48,16,56,24,50,18,58,26,12,44,4,36,14,46,6,38,60,28,52,20,62,30,54,22,3,35,11,43,1,33,9,41,51,19,59,27,49,17,57,25,15,47,7,39,13,45,5,37,63,31,55,23,61,29,53,21],by=(x,y)=>(B8[(y&7)*8+(x&7)]+.5)/64;
// basamaklı ton: v 0..1; dz: komşu tona karışan noktalı şeridin eni
const ton=(R,v,x,y,dz=.45)=>R[kis(Math.floor(v*R.length+(by(x,y)-.5)*dz),0,R.length-1)];
// basamaksız ton (uzun geçişlerde): iki komşu renk arası
const ara=(R,v)=>{const q=kis(v)*(R.length-1),i=Math.min(Math.floor(q),R.length-2);return karis(R[i],R[i+1],q-i)};
class T{constructor(w,h){this.w=w|0;this.h=h|0;this.d=new Float32Array(this.w*this.h*4)}
 i(x,y){return x<0||y<0||x>=this.w||y>=this.h?-1:((y|0)*this.w+(x|0))*4}
 koy(x,y,c,a=1){const i=this.i(x,y);if(i<0||a<=0)return;const d=this.d;if(a>=1||d[i+3]<=0){d[i]=c[0];d[i+1]=c[1];d[i+2]=c[2];d[i+3]=Math.max(a,d[i+3]);return}const A=a+d[i+3]*(1-a);for(let k=0;k<3;k++)d[i+k]=(c[k]*a+d[i+k]*d[i+3]*(1-a))/A;d[i+3]=A}
 dolu(x,y){const i=this.i(x,y);return i>=0&&this.d[i+3]>.5}
 bas(t,x0,y0,op=1){for(let y=0;y<t.h;y++)for(let x=0;x<t.w;x++){const j=(y*t.w+x)*4;if(t.d[j+3]>0)this.koy(x0+x,y0+y,[t.d[j],t.d[j+1],t.d[j+2]],t.d[j+3]*op)}}
 yaz(dosya){fs.mkdirSync(path.dirname(dosya),{recursive:true});const{w,h,d}=this,ham=Buffer.alloc(h*(w*4+1));for(let y=0;y<h;y++)for(let x=0;x<w*4;x++){const v=d[y*w*4+x];ham[y*(w*4+1)+1+x]=kis(Math.round((x&3)===3?v*255:v),0,255)}
  const crc=b=>{let c=~0;for(const x of b){c^=x;for(let k=0;k<8;k++)c=c>>>1^(c&1?0xEDB88320:0)}return~c>>>0},par=(t,b)=>{const o=Buffer.alloc(12+b.length);o.writeUInt32BE(b.length);o.write(t,4);b.copy(o,8);o.writeUInt32BE(zlib.crc32?zlib.crc32(o.subarray(4,8+b.length)):crc(o.subarray(4,8+b.length)),8+b.length);return o};const ih=Buffer.alloc(13);ih.writeUInt32BE(w);ih.writeUInt32BE(h,4);ih[8]=8;ih[9]=6;
  fs.writeFileSync(dosya,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),par('IHDR',ih),par('IDAT',zlib.deflateSync(ham,{level:6})),par('IEND',Buffer.alloc(0))]));return this}}
// biçim kâğıdı: her pikselde malzeme (m), açıklık (v), boyama en sonda. Kenar ışığı güneşe bakan boş komşudan bulunur
class Kagit{constructor(w,h){this.w=w;this.h=h;this.m=new Uint8Array(w*h);this.v=new Float32Array(w*h)}
 k(x,y,m,v=.5){x=Math.floor(x);y=Math.floor(y);if(x<0||y<0||x>=this.w||y>=this.h)return;const i=y*this.w+x;this.m[i]=m;this.v[i]=v}
 o(x,y){return x<0||y<0||x>=this.w||y>=this.h?0:this.m[y*this.w+x]}
 alan(x0,y0,x1,y1,f){for(let y=Math.floor(y0);y<=y1;y++)for(let x=Math.floor(x0);x<=x1;x++){const r=f(x,y);if(r)this.k(x,y,r[0],r[1])}}
 cok(P,m,v=.5){let a=1e9,b=-1e9;for(const p of P){a=Math.min(a,p[1]);b=Math.max(b,p[1])}for(let y=Math.floor(a);y<=b;y++){const X=[];for(let i=0;i<P.length;i++){const p=P[i],q=P[(i+1)%P.length];if((p[1]<=y+.5)!==(q[1]<=y+.5))X.push(p[0]+(y+.5-p[1])/(q[1]-p[1])*(q[0]-p[0]))}X.sort((s,t)=>s-t);for(let i=0;i+1<X.length;i+=2)for(let x=Math.ceil(X[i]-.5);x<=X[i+1]-.5;x++)this.k(x,y,m,typeof v==='function'?v(x,y):v)}}
 ciz(x0,y0,x1,y1,w0,w1,m,v=.5){const L=Math.hypot(x1-x0,y1-y0),n=Math.max(1,Math.ceil(L*1.5));for(let i=0;i<=n;i++){const t=i/n,w=kar(w0,w1,t)/2,cx=kar(x0,x1,t),cy=kar(y0,y1,t);if(w<.6){this.k(cx,cy,m,typeof v==='function'?v(0,t):v);continue}for(let j=-Math.ceil(w);j<=w;j++)for(let q=-Math.ceil(w);q<=w;q++)if(q*q+j*j<=w*w+.3){const u=(q*(y1-y0)-j*(x1-x0))/(L*w||1);this.k(cx+q,cy+j,m,typeof v==='function'?v(u,t):v)}}}
 // R: malzeme → {r: ton sırası, uc: kenar ışığı rengi, dz}. yon: güneşin yönü (piksel), kal: ışıklı kenarın eni
 boya(t,X,Y,R,{yon=[0,-1],kal=2,ek=null,op=1}={}){for(let y=0;y<this.h;y++)for(let x=0;x<this.w;x++){const m=this.o(x,y);if(!m)continue;const M=R[m];let c=ton(M.r,this.v[y*this.w+x],x+X,y+Y,M.dz??.45);if(M.uc){let e=0;for(let k=1;k<=(M.kal??kal);k++)if(!this.o(Math.round(x+yon[0]*k),Math.round(y+yon[1]*k))){e=k;break}if(e)c=e===1?M.uc:karis(M.uc,c,.35+.4*(e-2)/Math.max(1,kal-1))}if(ek)c=ek(c,x,y,m);t.koy(X+x,Y+y,c,op)}}}
module.exports={fs,path,kis,sm,adim,kar,mod,hash,rng,pn,karo,hex,RR,karis,by,ton,ara,T,Kagit};
