// Yontu: yükseklik alanından boyama. Bütün nesneler aynı ışığı alır: güneş arkada, ön yüz gölgede, gökten yumuşak ışık yukarıdan.
// Parlak güneş kenarı burada YOK; sahnede, güneşin ekrandaki yerine göre eklenir (isik.py; oyunda gölgelendirici).
const{kis,sm,adim,kar,mod,hash,rng,karo,karis,by,T}=require('./t.js');const PW=2048,PH=1024,{N,F}=karo(PW,PH);
const tonla=(R,v,x,y,dz=.30)=>R[kis(Math.floor(v*R.length+(by(x>>0,y>>0)-.5)*dz),0,R.length-1)];
// f(x,y) → [z, malzeme, ek ton] | null. R: malzeme → renk dizisi. dip: yere değen yerin y'si (orada koyulaşır, soğur)
function yontu(w,h,f,R,{taban=.42,kon=.50,dip=null,dipBoy=46,dipGuc=.20,ust=.10,dz=.30,ek=null,oran=.35,ao=1}={}){
 const z=new Float32Array(w*h).fill(-99),m=new Uint8Array(w*h),E=new Float32Array(w*h),t=new T(w,h);
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const r=f(x,y);if(r){const i=y*w+x;z[i]=r[0];m[i]=r[1]||1;E[i]=r[2]||0}}
 const Z=(x,y,o)=>{if(x<0||y<0||x>=w||y>=h)return o-3;const v=z[y*w+x];return v<-90?o-3:v};let y0=h;for(let i=0;i<w*h&&y0===h;i++)if(m[i])y0=i/w|0;
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=y*w+x,o=z[i];if(o<-90)continue;const dx=(Z(x+1,y,o)-Z(x-1,y,o))*.28+(Z(x+3,y,o)-Z(x-3,y,o))*.08,dy=(Z(x,y+1,o)-Z(x,y-1,o))*.28+(Z(x,y+3,o)-Z(x,y-3,o))*.08,l=Math.sqrt(dx*dx+dy*dy+1);
  let a=0;for(const[r,g]of[[2,.045],[5,.030],[11,.016]])a+=Math.max(0,(Z(x-r,y,o)+Z(x+r,y,o)+Z(x,y-r,o)*1.3+Z(x,y+r,o)*.7)/4-o)*g;
  let v=taban+(dy*.92-Math.abs(dx)*oran*.4-dx*.10)/l*kon-Math.min(a*ao,.30)+E[i];
  if(dip!==null){const u=(dip-y)/dipBoy;v-=dipGuc*Math.pow(kis(1-u),1.5);v+=ust*kis((dip-y)/(dip-y0)-.45)}
  let c=tonla(R[m[i]],v,x,y,dz);if(ek)c=ek(c,x,y,m[i],v);t.koy(x,y,c)}
 t.z=z;t.m=m;return t}
// yontulmuş düz yüzler: her göz ayrı eğik düzlem; komşu yüzler keskin sırtla ayrılır. → [z, kenara uzaklık, göz no]
const yuzler=(g,s,{ya=1,egim=.34}={})=>{const nx=Math.round(PW/g),ny=Math.round(PH/(g*ya)),gx=PW/nx,gy=PH/ny;return(x,y)=>{const X=x/gx,Y=y/gy,ci=Math.floor(X),cj=Math.floor(Y);let a=9e9,b=9e9,ku=0,kv=0,qx=0,qy=0;for(let j=-1;j<=1;j++)for(let i=-1;i<=1;i++){const u=mod(ci+i,nx),v=mod(cj+j,ny),px=ci+i+.15+.7*hash(u,v,s),py=cj+j+.15+.7*hash(u,v,s+1),d=(X-px)**2+(Y-py)**2;if(d<a){b=a;a=d;ku=u;kv=v;qx=px;qy=py}else if(d<b)b=d}
 const kx=(hash(ku,kv,s+2)-.5)*2*egim,ky=(hash(ku,kv,s+3)-.5)*2*egim;return[(X-qx)*gx*kx+(Y-qy)*gy*ky+(hash(ku,kv,s+4)-.5)*g*.10,Math.sqrt(b)-Math.sqrt(a),hash(ku,kv,s+5)]}};
// tabaka: bütün kayalarda aynı dizilim (ince-kalın yataklar). y: aşağı doğru artar → [çıkıntı, yatağa uzaklık, katman no]
const KAL=[26,11,34,17,9,41,14,23,30,12,39];const TOP=KAL.reduce((a,b)=>a+b,0);
const tabaka=(y,s=0)=>{let q=mod(y+s*37,TOP),i=0;while(q>=KAL[i]){q-=KAL[i];i++}const n=mod(Math.floor((y+s*37)/TOP),PH/TOP)*20+i;return[(hash(n,3,s+9)-.5)*2,Math.min(q,KAL[i]-q),n,q/KAL[i],i]};
// kaya yüzeyi: tabaka + yontuk yüz + çatlak. zb: gövde yüksekliği, katki: ölçek
const Y1=yuzler(74,501,{ya:.70,egim:.44}),Y2=yuzler(22,611,{ya:.8,egim:.34});
const kaya=(x,y,zb,{s=0,guc=1,yat=1,eg=0,cat=1}={})=>{const wx=x+(N(x,y,46,46,s+21)-.5)*16+(N(x,y,12,12,s+22)-.5)*4,wy=y+(N(x,y,46,46,s+23)-.5)*16+(N(x,y,12,12,s+24)-.5)*4,a=Y1(wx+s*91,wy),b=Y2(wx,wy+s*57),t=tabaka(wy+x*eg+(N(x,s,90,9,s+30)-.5)*14,s);
 let z=zb+a[0]*.85*guc+b[0]*.13*guc+t[0]*2.0*yat,ek=(a[2]-.5)*.10+(b[2]-.5)*.02+(F(x,y,60,40,s+31,2)-.5)*.10+t[0]*.025*yat;
 const cg=N(wx,wy,64,64,s+35);if(cat&&a[1]<.05&&cg>.70){z-=1.8*(1-a[1]/.05)*guc;ek-=.05}if(yat&&t[1]<1.5&&N(x,t[2]*31,74,9,s+33)>.68){z-=3.2*(1-t[1]/1.5);ek-=.10}return[z,1,ek]};
// çatlak çizgileri: [x,y,açı,boy,kalınlık] listesinden uzaklık alanı (küçük resimlerde yeter)
const catlaklar=(W,H,L,s=1)=>{const d=new Float32Array(W*H).fill(99);const sur=(x,y,a,L_,k,b)=>{for(let i=0;i<L_;i++){const w=Math.max(.5,k*(1-i/L_*.8)*(.6+.8*N(i,s*9+b,6,9,s)));for(let j=-4;j<=4;j++)for(let q=-4;q<=4;q++){const X=x+q|0,Y=y+j|0;if(X<0||Y<0||X>=W||Y>=H)continue;const e=Math.hypot(q,j)-w,n=Y*W+X;if(e<d[n])d[n]=e}const A=a+(N(i,s*13+b*7,15,9,s+3)-.5)*1.7+(N(i,s*17+b*5,5,9,s+4)-.5)*.8;x+=Math.cos(A);y+=Math.sin(A);if(i%26===18&&b<2)sur(x,y,a+(hash(i,s,b)<.5?-1:1)*(.7+.5*hash(i,s,b+3)),L_*.36,k*.55,b+1)}};for(const[x,y,a,l,k]of L)sur(x,y,a,l,k,0);return(x,y)=>x<0||y<0||x>=W||y>=H?99:d[(y|0)*W+(x|0)]};
// köşeli kütle: üst üste binen düz yüzlü taş
const kutle=(cx,cy,rx,ry,s,n=8,kap=.55)=>{const P=[];for(let i=0;i<n;i++){const a=(i+.55*hash(i,s,1))*6.283/n+s;P.push([Math.cos(a)/rx,Math.sin(a)/ry,.80+.24*hash(i,s,2),.8+.9*hash(i,s,3)])}const b=Math.min(rx,ry),k1=(hash(s,1,4)-.5)*.5,k2=(hash(s,2,4)-.7)*.5,k3=(hash(s,3,4)-.2)*.6,k4=(hash(s,4,4)-.3)*.4;return(x,y)=>{const dx=x-cx,dy=y-cy;let z=b*kap+k1*dx+k2*dy;z=Math.min(z,b*(kap+.06)+k3*dx+k4*dy);for(const p of P)z=Math.min(z,(p[2]-p[0]*dx-p[1]*dy)*b*p[3]);return z>0?z:null}};
const BUY=yuzler(170,711,{ya:.62,egim:.50});module.exports={BUY,PW,PH,N,F,tonla,yontu,yuzler,tabaka,kaya,catlaklar,kutle};
