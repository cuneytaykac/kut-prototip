// Kül Bozkırı çizim kitaplığı: hepsi kodla, dizinli renk (palet), 1080p'de 1 piksel. Bağımlılık yok.
const fs=require('fs'),zlib=require('zlib');
const hash=(x,y,s=0)=>{let h=Math.imul(x|0,374761393)+Math.imul(y|0,668265263)+Math.imul(s|0,2147483629)|0;h=Math.imul(h^h>>>13,1274126177);h=Math.imul(h^h>>>15,2246822519);return((h^h>>>16)>>>0)/4294967296};
const sm=t=>t*t*(3-2*t);
const noise=(x,y,s=0)=>{const xi=Math.floor(x),yi=Math.floor(y),u=sm(x-xi),v=sm(y-yi);const a=hash(xi,yi,s),b=hash(xi+1,yi,s),c=hash(xi,yi+1,s),d=hash(xi+1,yi+1,s);return a+(b-a)*u+(c-a)*v+(a-b-c+d)*u*v};
const fbm=(x,y,s=0,o=4)=>{let a=.5,t=0,n=0;for(let i=0;i<o;i++){t+=a*noise(x,y,s+i*17);n+=a;x=x*2.03+11.3;y=y*2.03+7.7;a*=.5}return t/n};
const rng=seed=>{let t=seed*7919+13|0;const f=(a=1,b)=>{t=t+0x6D2B79F5|0;let r=Math.imul(t^t>>>15,1|t);r=r+Math.imul(r^r>>>7,61|r)^r;r=((r^r>>>14)>>>0)/4294967296;return b===undefined?r*a:a+r*(b-a)};return f};
const kis=(v,a=0,b=1)=>v<a?a:v>b?b:v;
const hex=h=>[parseInt(h.slice(1,3),16),parseInt(h.slice(3,5),16),parseInt(h.slice(5,7),16)];
const IS=[-.55,-.68,.48]; // ışık: sol üst

class K{ // katman ya da nesne; 0 saydam, n palet n-1
 constructor(w,h,x0=0,y0=0){this.w=w|0;this.h=h|0;this.x0=x0|0;this.y0=y0|0;this.b=new Uint8Array(this.w*this.h)}
 al(x,y){x=(x|0)-this.x0;y=(y|0)-this.y0;return x<0||y<0||x>=this.w||y>=this.h?0:this.b[y*this.w+x]}
 koy(x,y,i){x=Math.floor(x)-this.x0;y=Math.floor(y)-this.y0;if(x<0||y<0||x>=this.w||y>=this.h)return;this.b[y*this.w+x]=i+1}
 sil(x,y){x=(x|0)-this.x0;y=(y|0)-this.y0;if(x<0||y<0||x>=this.w||y>=this.h)return;this.b[y*this.w+x]=0}
 // ton: v 0..1, [lo,hi] palet aralığı; öbek gürültüsüyle elle çizilmiş gibi basamaklanır
 ton(x,y,v,lo,hi,j=.9){const n=hi-lo+1;const q=v*n+(noise(x/3.1,y/2.3,5)-.5)*j;this.koy(x,y,lo+kis(Math.floor(q),0,n-1))}
 bas(o,x,y,{cevir=false,kay=0,alt=0,ust=99}={}){x|=0;y|=0;for(let j=0;j<o.h;j++)for(let i=0;i<o.w;i++){const c=o.b[j*o.w+(cevir?o.w-1-i:i)];if(c)this.koy(x+i,y+j,kay?kis(c-1+kay,alt,ust):c-1)}}
}
// kenar: sağ/alt koyu, sol/üst açık (seçmeli dış çizgi)
function kenar(o,{koyu=2,acik=1,lo=0,hi=99}={}){const s=o.b.slice(),w=o.w,h=o.h;for(let y=0;y<h;y++)for(let x=0;x<w;x++){const c=s[y*w+x];if(!c)continue;const r=x+1>=w||!s[y*w+x+1],d=y+1>=h?0:!s[(y+1)*w+x],l=x<1||!s[y*w+x-1],u=y<1||!s[(y-1)*w+x];
 if(r||d)o.b[y*w+x]=Math.max(lo+1,c-koyu);else if(l||u)o.b[y*w+x]=Math.min(hi+1,c+acik)}}
// kül örtüsü: üste bakan yüzeylere birikir
function kul(o,{kal=9,lo,hi,seed=1,olc=14,yat=4,basla=0}={}){const s=o.b.slice(),w=o.w,h=o.h,D=(x,y)=>x>=0&&y>=0&&x<w&&y<h&&s[y*w+x]>0;
 for(let x=0;x<w;x++){let bos=99;for(let y=basla;y<h;y++){if(!D(x,y)){bos++;continue}if(bos>10){let e=0;for(let k=2;k<=yat;k++){if(!D(x-k,y+k)||D(x-k,y-k-1))e++;if(!D(x+k,y+k)||D(x+k,y-k-1))e++}
   const f=1-e/(2*(yat-1));if(f>.3){const t=kal*f*(.35+1.1*noise((x+o.x0)/olc,y/40,seed))+noise((x+o.x0)/2.2,y/9,seed+3)*3;const up=Math.round(kal*.18*f);
    for(let k=-up;k<t;k++){if(k>0&&!D(x,y+k))break;const q=k/t;const i=q<.45?hi:q<.8?hi-1:hi-2;if(y+k>=0)o.b[(y+k)*w+x]=Math.max(lo,i)+1}}}bos=0}}}
// yontulmuş kaya: dışbükey çok yüzlü, yüzey yüzey ton
function kaya(w,h,seed,{lo,hi,n=16,taban=.55,puruz=.1,koyu=2}={}){const o=new K(w,h),r=rng(seed),P=[];
 for(let k=0;k<n;k++){const a=r(Math.PI*2),t=k<n*.45?r(1.15,1.5):r(.15,1.05);const nx=Math.cos(a)*Math.sin(t),ny=Math.sin(a)*Math.sin(t),nz=Math.cos(t);P.push([nx,ny,nz,r(.72,.98)*(t>1.1?.95:.62)])}
 const f=new Int16Array(w*h).fill(-1);
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){let u=(x/w*2-1),v=(y/h*(1+taban)-1);u+=(noise(x/6,y/6,seed)-.5)*puruz+(noise(x/2,y/2,seed)-.5)*puruz*.3;v+=(noise(x/6,y/6,seed+9)-.5)*puruz;let z=9,m=-1;for(let k=0;k<n;k++){const p=P[k],q=(p[3]-p[0]*u-p[1]*v)/p[2];if(q<z){z=q;m=k}}if(z>0)f[y*w+x]=m}
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const m=f[y*w+x];if(m<0)continue;const p=P[m];let v=.34+.62*(p[0]*IS[0]+p[1]*IS[1]+p[2]*IS[2]);v+=(noise(x/7,y/4,seed+2)-.5)*.3;v-=kis(y/h-.6)*.35;
  const a=x+1<w?f[y*w+x+1]:-1,b=y+1<h?f[(y+1)*w+x]:-1;if(a>=0&&a!=m){const q=P[a];v+=(p[0]*IS[0]+p[1]*IS[1])>(q[0]*IS[0]+q[1]*IS[1])?.22:-.2}else if(b>=0&&b!=m)v+=.12;
  if(noise(x/11+y/30,y/5,seed+4)>.86)v-=.25;o.ton(x,y,v,lo,hi)}
 kenar(o,{koyu,lo,hi});return o}
// taş örgüsü: hücre hücre; sx,sy hücre ölçüsü; döner [ton, derz, kimlik]
function orgu(x,y,sx,sy,s,dz=.8){const v=y/sy,yi=Math.floor(v);let b1=9,b2=9,cx=0,cy=0,id=0;for(let j=-1;j<=1;j++){const r=yi+j,u=x/sx+(r&1?.5:0)+hash(r,3,s)*.3,xi=Math.floor(u);for(let i=-1;i<=1;i++){const c=xi+i,px=c+.5+(hash(c,r,s)-.5)*dz,py=r+.5+(hash(c,r,s+1)-.5)*dz*.7;const dx=(u-px),dy=(v-py),d=Math.max(Math.abs(dx)*1.05,Math.abs(dy)*1.0)*.65+Math.hypot(dx,dy)*.45;if(d<b1){b2=b1;b1=d;cx=dx;cy=dy;id=c*7919+r*104729}else if(d<b2)b2=d}}
 return[.52+(hash(id,1,s)-.5)*.34-cx*.42-cy*.5,b2-b1,id]}
// kaya duvarı: düzensiz bloklar
function duvarTon(x,y,s,sx=60,sy=26){const wx=x+(fbm(x/40,y/30,s,2)-.5)*50,wy=y+(fbm(x/50,y/30,s+5,2)-.5)*34;const [t,d]=orgu(wx,wy,sx,sy,s,.95);const [t2,d2]=orgu(wx+31,wy+7,sx/3.1,sy/2.4,s+8,.95);let v=t*.72+t2*.28;if(d<.05)v-=.42;else if(d<.1)v-=.14;if(d2<.05)v-=.13;return v}
// silindirik parça (dal, direk, halka): a->b kalınlık ra->rb
function boru(o,ax,ay,bx,by,ra,rb,lo,hi,{seed=1,damar=.35,kay=0,kes=false}={}){const dx=bx-ax,dy=by-ay,L=Math.hypot(dx,dy)||1,ux=dx/L,uy=dy/L,R=Math.max(ra,rb)+1;const x0=Math.floor(Math.min(ax,bx)-R),x1=Math.ceil(Math.max(ax,bx)+R),y0=Math.floor(Math.min(ay,by)-R),y1=Math.ceil(Math.max(ay,by)+R);
 for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++){const px=x+.5-ax,py=y+.5-ay;let t=(px*ux+py*uy)/L;if(kes&&(t<0||t>1))continue;t=kis(t);const qx=px-t*L*ux,qy=py-t*L*uy,d=Math.hypot(qx,qy),r=ra+(rb-ra)*t;const kn=r>4?(noise((t*L+kay)/7,3,seed)-.5)*r*.18:0;if(d>r+kn)continue;
  const s=(px*-uy+py*ux)/Math.max(r,.7);const nx=-uy*s,ny=ux*s,nz=Math.sqrt(Math.max(0,1-s*s));let v=.36+.6*(nx*IS[0]+ny*IS[1]+nz*IS[2]);if(r>2){const g=noise((t*L+kay)/16,s*3.4+seed,seed);v+=(g-.5)*damar*1.4;if(g<.24)v-=.25}o.ton(x,y,v,lo,hi,.7)}}
// çokgen içi
const icinde=(P,x,y)=>{let c=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const a=P[i],b=P[j];if((a[1]>y)!=(b[1]>y)&&x<(b[0]-a[0])*(y-a[1])/(b[1]-a[1])+a[0])c=!c}return c};
function dalga(x,s,...k){let t=0;for(let i=0;i<k.length;i+=2)t+=(noise(x/k[i],i*3.7,s+i)-.5)*2*k[i+1];return t}
// ---- PNG
const CRC=(()=>{const t=new Int32Array(256);for(let n=0;n<256;n++){let c=n;for(let k=0;k<8;k++)c=c&1?-306674912^c>>>1:c>>>1;t[n]=c}return t})();
const crc=b=>{let c=-1;for(let i=0;i<b.length;i++)c=CRC[(c^b[i])&255]^c>>>8;return(c^-1)>>>0};
const parca=(t,d)=>{const b=Buffer.alloc(12+d.length);b.writeUInt32BE(d.length);b.write(t,4,'latin1');d.copy(b,8);b.writeUInt32BE(crc(b.subarray(4,8+d.length)),8+d.length);return b};
function pngYaz(ad,w,h,rgba){const s=w*4,r=Buffer.alloc((s+1)*h);for(let y=0;y<h;y++)Buffer.from(rgba.buffer,rgba.byteOffset+y*s,s).copy(r,y*(s+1)+1);const H=Buffer.alloc(13);H.writeUInt32BE(w);H.writeUInt32BE(h,4);H[8]=8;H[9]=6;fs.writeFileSync(ad,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),parca('IHDR',H),parca('IDAT',zlib.deflateSync(r,{level:7})),parca('IEND',Buffer.alloc(0))]))}
function pngDizin(ad,k,pal){ // paletli, saydamlı
 const r=Buffer.alloc((k.w+1)*k.h);for(let y=0;y<k.h;y++)Buffer.from(k.b.buffer,y*k.w,k.w).copy(r,y*(k.w+1)+1);const H=Buffer.alloc(13);H.writeUInt32BE(k.w);H.writeUInt32BE(k.h,4);H[8]=8;H[9]=3;fs.writeFileSync(ad,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),parca('IHDR',H),parca('PLTE',Buffer.from([0,0,0,...pal.flat()])),parca('tRNS',Buffer.from([0])),parca('IDAT',zlib.deflateSync(r,{level:9})),parca('IEND',Buffer.alloc(0))]))}
function pngOku(ad){const b=fs.readFileSync(ad);let p=8,w,h,ct,pal,tr;const D=[];while(p<b.length){const n=b.readUInt32BE(p),t=b.toString('latin1',p+4,p+8),d=b.subarray(p+8,p+8+n);if(t=='IHDR'){w=d.readUInt32BE(0);h=d.readUInt32BE(4);ct=d[9]}else if(t=='IDAT')D.push(d);else if(t=='PLTE')pal=d;else if(t=='tRNS')tr=d;p+=12+n}
 const r=zlib.inflateSync(Buffer.concat(D)),bp=ct==6?4:ct==2?3:1,s=w*bp,o=Buffer.alloc(s*h);for(let y=0;y<h;y++){const f=r[y*(s+1)];for(let x=0;x<s;x++){const a=x>=bp?o[y*s+x-bp]:0,u=y?o[(y-1)*s+x]:0,c=x>=bp&&y?o[(y-1)*s+x-bp]:0;let q=0;if(f==1)q=a;else if(f==2)q=u;else if(f==3)q=a+u>>1;else if(f==4){const z=a+u-c,A=Math.abs(z-a),B=Math.abs(z-u),C=Math.abs(z-c);q=A<=B&&A<=C?a:B<=C?u:c}o[y*s+x]=r[y*(s+1)+1+x]+q}}
 const R=new Uint8Array(w*h*4);for(let i=0;i<w*h;i++){if(bp==4)R.set(o.subarray(i*4,i*4+4),i*4);else if(bp==3){R.set(o.subarray(i*3,i*3+3),i*4);R[i*4+3]=255}else{const c=o[i];R[i*4]=pal[c*3];R[i*4+1]=pal[c*3+1];R[i*4+2]=pal[c*3+2];R[i*4+3]=tr&&c<tr.length?tr[c]:255}}return{w,h,d:R}}
module.exports={hash,noise,fbm,rng,kis,hex,sm,IS,K,kenar,kul,kaya,orgu,duvarTon,boru,icinde,dalga,pngYaz,pngDizin,pngOku};
