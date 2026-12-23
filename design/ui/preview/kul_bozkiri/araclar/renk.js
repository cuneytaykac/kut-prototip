// Renk ve ışık takımı: rampalar (gölge rengi -> ışık rengi), tuval, gök, bulut, ışık huzmesi, parlak kenar.
const C=require('./cizim.js');const{hash,noise,fbm,rng,kis,hex,sm,K,dalga}=C;const W=+process.env.KUT_GENIS||1920,H=1080;/* KUT_GENIS: hareket.js kamera payı için geniş çizer */
// ---- OKLab karışım: ara renkler çamurlaşmaz
const l1=v=>(v/=255)<=.04045?v/12.92:((v+.055)/1.055)**2.4,l2=v=>Math.round(255*kis(v<=.0031308?v*12.92:1.055*v**(1/2.4)-.055));
const lab=c=>{const r=l1(c[0]),g=l1(c[1]),b=l1(c[2]),l=Math.cbrt(.4122*r+.5363*g+.0515*b),m=Math.cbrt(.2119*r+.6807*g+.1074*b),s=Math.cbrt(.0883*r+.2817*g+.63*b);return[.2105*l+.7936*m-.0041*s,1.978*l-2.4286*m+.4506*s,.0259*l+.7828*m-.8087*s]};
const rgb=q=>{const l=(q[0]+.3963*q[1]+.2158*q[2])**3,m=(q[0]-.1056*q[1]-.0639*q[2])**3,s=(q[0]-.0895*q[1]-1.2915*q[2])**3;return[l2(4.0767*l-3.3077*m+.231*s),l2(-1.2685*l+2.6098*m-.3413*s),l2(-.0042*l-.7034*m+1.7076*s)]};
const R=c=>typeof c==='string'?hex(c):c;
const karis=(a,b,t)=>{const p=lab(R(a)),q=lab(R(b));return rgb([0,1,2].map(i=>p[i]+(q[i]-p[i])*t))};
const rampa=(d,n=15)=>{d=d.map(R);return Array.from({length:n},(_,i)=>{const t=i/(n-1)*(d.length-1),k=Math.min(d.length-2,t|0);return karis(d[k],d[k+1],t-k)})};
// malzeme: 15 ton + [15] parlak kenar + [16] is
const mal=(d,rim,is)=>{const r=rampa(d);r[15]=R(rim||d[d.length-1]);r[16]=R(is||d[0]);return r};
const pusla=(m,c,t)=>m.map(q=>karis(q,c,t));
const B8=[0,32,8,40,2,34,10,42,48,16,56,24,50,18,58,26,12,44,4,36,14,46,6,38,60,28,52,20,62,30,54,22,3,35,11,43,1,33,9,41,51,19,59,27,49,17,57,25,15,47,7,39,13,45,5,37,63,31,55,23,61,29,53,21].map(v=>(v+.5)/64);
const by=(x,y)=>B8[(y&7)*8+(x&7)];
class T{constructor(){this.d=new Uint8ClampedArray(W*H*4);this.e=new Uint8Array(W*H);this.iz=0;this.gl=[]}
 koy(x,y,c){x=Math.floor(x);y=Math.floor(y);if(x<0||y<0||x>=W||y>=H)return;const i=(y*W+x)*4,d=this.d;this.e[y*W+x]=this.iz;d[i]=c[0];d[i+1]=c[1];d[i+2]=c[2];d[i+3]=255}
 kar(x,y,c,a){x=Math.floor(x);y=Math.floor(y);if(x<0||y<0||x>=W||y>=H||a<=0)return;const i=(y*W+x)*4,d=this.d;if(!d[i+3])return;d[i]+=(c[0]-d[i])*a;d[i+1]+=(c[1]-d[i+1])*a;d[i+2]+=(c[2]-d[i+2])*a}
 // basamaklı karışım: n basamak, serpme geçiş
 kars(x,y,c,a,n=5){const q=Math.floor(a*n+by(x,y));if(q>0)this.kar(x,y,c,q/n)}
 ton(x,y,v,m,n=7,dw=.5){this.koy(x,y,m[sev(x,y,v,n,dw)])}
 bas(o,x,y,m,{cevir=false}={}){x|=0;y|=0;for(let j=0;j<o.h;j++)for(let i=0;i<o.w;i++){const c=o.b[j*o.w+(cevir?o.w-1-i:i)];if(c)this.koy(x+i,y+j,m[c-1])}}}
const sev=(x,y,v,n,dw)=>{const q=v*n+(by(x|0,y|0)*.55+noise(x/3.3,y/2.6,5)*.45-.5)*dw;return Math.round(kis(Math.floor(q),0,n-1)*14/(n-1))};
const kt=(o,x,y,v,n=7,dw=.45)=>o.koy(x,y,sev(x+o.x0,y+o.y0,v,n,dw));
// parlak kenar: ışığa bakan sınır; ters yanda koyu ince sınır
function isikKenar(o,lx,ly,{w=2,koyu=3,i1=15,ek=2}={}){const s=o.b.slice(),q=(x,y)=>x<0||y<0||x>=o.w?0:y>=o.h?1:s[y*o.w+x],n=Math.hypot(lx,ly)||1;lx/=n;ly/=n;
 for(let y=0;y<o.h;y++)for(let x=0;x<o.w;x++){const c=s[y*o.w+x];if(!c)continue;if(!q(Math.round(x+lx*w),Math.round(y+ly*w)))o.b[y*o.w+x]=i1+1;else if(ek&&!q(Math.round(x+lx*(w+ek)),Math.round(y+ly*(w+ek)))&&c<16)o.b[y*o.w+x]=Math.min(15,c+3);else if(koyu&&c<16&&!q(Math.round(x-lx*1.4),Math.round(y-ly*1.4)))o.b[y*o.w+x]=Math.max(1,c-koyu)}return o}
// gök: [y, renk] durakları, basamaklı ve serpme geçişli; güneş çevresinde ışık
function gok(t,d,{n=26,ufuk,s=1,oyna=34,gx,gy,isik,yay=[420,300],guc=.8}){const L=[];for(let i=0;i<n;i++){const q=i/(n-1)*d[d.length-1][0];let k=0;while(k<d.length-2&&q>d[k+1][0])k++;L.push(karis(d[k][1],d[k+1][1],kis((q-d[k][0])/(d[k+1][0]-d[k][0]))))}
 const gn=10,Q=L.map(c=>Array.from({length:gn+1},(_,g)=>karis(c,isik||c,g/gn)));
 for(let y=0;y<ufuk+60;y++)for(let x=0;x<W;x++){const yy=y+(fbm(x/620,y/150,s,3)-.5)*oyna*2*(1-.5*y/ufuk);const b=by(x,y);const i=kis(Math.floor(yy/ufuk*(n-1)+b*.95),0,n-1);let g=0;if(isik){const a=Math.hypot((x-gx)/yay[0],(y-gy)/yay[1]);g=kis(Math.floor(guc*Math.exp(-a*1.25)*gn+b*.9),0,gn)}t.koy(x,y,Q[i][g])}}
// hacimli bulut: topaklar; ışık güneşten gelir, altı gölge renginde erir
function bulut(t,{x,y,w,h,s,m,gx,gy,n=70,erit=.3,yer=.3,kb=[.1,.26]}){const r=rng(s),BW=w|0,BH=h*2|0,TY=h*1.62,Z=new Float32Array(BW*BH),OX=x-w/2|0,OY=y-TY|0;
 // iki üç tepeli zarf, içi büyük, kenarı küçük topak
 const tp=[r(-.5,-.15),r(.1,.5),r(-.1,.2)],te=[r(.62,.86),r(.55,.9),r(.6,.74)],tg=[r(.34,.46),r(.32,.46),r(.5,.7)];const zarf=u=>{let e=.24*Math.pow(Math.max(0,1-u*u),.6);for(let k=0;k<3;k++)e=Math.max(e,te[k]*Math.exp(-(((u-tp[k])/tg[k])**2)));return e*Math.pow(Math.max(0,1-Math.abs(u)**3),.7)};
 const koy=(px,py,Q,k)=>{for(let j=-Q|0;j<=Q;j++)for(let i=-Q*1.12|0;i<=Q*1.12;i++){const a=Math.atan2(j,i),R0=Q*(.9+.14*noise(Math.cos(a)*2.2+k,Math.sin(a)*2.2+k,s)),d=Math.hypot(i/1.1,j)/R0;if(d>1)continue;const X=px+i|0,Y=py+j|0;if(X<0||Y<0||X>=BW||Y>=BH)continue;const z=Q*.75*Math.sqrt(1-d*d)+Q*.35+6;if(z>Z[Y*BW+X])Z[Y*BW+X]=z}};
 // iç dolgu: oyuk kalmasın
 for(let X=0;X<BW;X++){const e=zarf(X/BW*2-1)*h*1.25*.86;for(let Y=TY-e|0;Y<TY+h*.12&&Y<BH;Y++)if(Y>=0)Z[Y*BW+X]=h*.17+Math.min(h*.12,(Y-TY+e)*.4)}
 for(let k=0;k<n;k++){const u=r(-.94,.94),e=zarf(u)*h*1.25,Q=Math.max(7,h*r(kb[0],kb[1])*(.35+zarf(u)*.8)),q=Math.pow(r(),.75);koy(BW/2+u*w/2,TY-Math.max(0,e-Q)*q,Q,k)}
 for(let k=0;k<n*1.6;k++){const u=r(-.96,.96),e=zarf(u)*h*1.25,Q=Math.max(5,h*r(.035,.09));koy(BW/2+u*w/2,TY-e+r(0,Q*2.2),Q,k+500)}
 // yüzeyi yumuşat: topak arası çizgi kalmasın, dış kenar topaklı kalsın
 const yum=(A,q)=>{const B=new Float32Array(A.length);for(let Y=0;Y<BH;Y++){let a=0;for(let X=-q;X<BW;X++){if(X+q<BW)a+=A[Y*BW+X+q];if(X-q-1>=0)a-=A[Y*BW+X-q-1];if(X>=0)B[Y*BW+X]=a/(2*q+1)}}const D=new Float32Array(A.length);for(let X=0;X<BW;X++){let a=0;for(let Y=-q;Y<BH;Y++){if(Y+q<BH)a+=B[(Y+q)*BW+X];if(Y-q-1>=0)a-=B[(Y-q-1)*BW+X];if(Y>=0)D[Y*BW+X]=a/(2*q+1)}}return D};
 const z1=yum(Z,3),z2=yum(yum(Z,Math.max(8,h*.12|0)),Math.max(8,h*.12|0));let lx=gx-x,ly=gy-(y-h*.5);const l=Math.hypot(lx,ly)||1;lx/=l;ly/=l;const o=new K(BW,BH),g=(A,X,Y,q)=>[(A[Y*BW+Math.min(BW-1,X+q)]-A[Y*BW+Math.max(0,X-q)])/(2*q),(A[Math.min(BH-1,Y+q)*BW+X]-A[Math.max(0,Y-q)*BW+X])/(2*q)];
 for(let Y=0;Y<BH;Y++)for(let X=0;X<BW;X++){if(!Z[Y*BW+X])continue;const[a,b]=g(z1,X,Y,2),[c,d]=g(z2,X,Y,4);const n1=-(a*lx+b*ly)/Math.sqrt(1+a*a+b*b),n2=-(c*lx+d*ly)/Math.sqrt(.35+c*c+d*d);const al=kis((Y-TY+h*.95)/(h*1.05));const ust=kis(1-(Y-(TY-zarf(X/BW*2-1)*h*1.25))/(h*.34));const v=.5+n1*(.07+.17*ust)+n2*.3+((X/BW*2-1)*lx*.22)+ust*.16-al*al*.36;kt(o,X,Y,v,7,.55)}
 isikKenar(o,lx,ly,{w:2,koyu:0,ek:3});
 for(let j=0;j<BH;j++)for(let i=0;i<BW;i++){const c=o.b[j*BW+i];if(!c)continue;const q=(j-(TY-h*erit))/(h*erit*1.25)+(fbm((i+OX)/120,j/11,s+9,2)-.5)*.8;if(q<=0)t.koy(OX+i,OY+j,m[c-1]);else t.kars(OX+i,OY+j,m[c-1],kis(1-q),7)}return o}
// uzun ince bulut şeridi: alttan ya da üstten ışıklı, temiz kenarlı
function serit(t,{x,y,w,h,s,m,alt=1}){for(let i=0;i<w;i++){const u=i/w*2-1,e=Math.pow(Math.max(0,1-u*u),.8);const a=fbm((x+i)/150,1,s,4),b=fbm((x+i)/60,2,s+4,3);const th=h*e*(.25+1.3*kis((a-.32)*2.2));if(th<1)continue;const y0=y-th*(.45+.5*b),y1=y+th*.42;for(let j=y0;j<y1;j++){const q=(j-y0)/(y1-y0);let v=alt?.12+q*q*.85:.9-q*.8;v+=(fbm((x+i)/70,j/9,s+7,2)-.5)*.35;const X=x-w/2+i;if(th<h*.22&&by(X,j|0)>th/(h*.22))continue;t.ton(X,j,v,m,6,.5)}t.koy(x-w/2+i,alt?y1:y0,m[15])}}
// ışık huzmeleri
function huzme(t,{gx,gy,c,guc=.35,s=1,r0=60,r1=1100,sik=9,aci=null,n=5}){c=R(c);for(let y=0;y<H;y++)for(let x=0;x<W;x++){const dx=x-gx,dy=y-gy,d=Math.hypot(dx,dy);if(d<r0||d>r1)continue;const a=Math.atan2(dy,dx);let g=1;if(aci){const q=Math.abs(((a-aci[0]+9.4248)%6.2832)-3.1416);g=kis(1.3-q/aci[1]);if(g<=0)continue}const f=noise(a*sik+40,1,s)*.65+noise(a*sik*2.7+9,2,s)*.35;const v=sm(kis((f-.5)*4.2))*g*kis((d-r0)/120)*Math.pow(1-d/r1,1.1);if(v>.02)t.kars(x,y,c,v*guc,n*2)}}
const diskk=(t,gx,gy,r,m)=>{for(let j=-r-2;j<=r+2;j++)for(let i=-r-2;i<=r+2;i++){const d=Math.hypot(i,j)+(noise((gx+i)/6,(gy+j)/6,3)-.5)*1.4;if(d<r)t.koy(gx+i,gy+j,m[d<r*.9?1:0])}};
module.exports={...C,W,H,karis,rampa,mal,pusla,by,T,sev,kt,isikKenar,gok,bulut,serit,huzme,diskk,R};
