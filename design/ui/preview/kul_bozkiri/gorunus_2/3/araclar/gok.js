// Gökyüzü: kabarık, katmanlı kül bulutu. Bulut topaklardan kurulur; sıra sıra dizilir, göğün çoğunu örter.
// Aralıklar (AR) yalnız istenen yerde açılır; ışık ve huzme oradan gelir. Her topak kendi döngüsünde şişer, sağa kayar, söner: TT saniyede başa döner.
const{kis,sm,kar,mod,hash,rng,pn,karis,by,RR}=require('./t.js');const TT=7,HIZ=6;
const BR=RR('#33434c','#3b4e57','#465b63','#53696f','#637a7c','#778c88','#929b87','#b9ae85','#dcc284','#f6dc9b'),UC=RR('#fff3cb','#ffe3a0','#f7c678'),GK=RR('#fffdf0','#fff6d6','#ffecb8','#fbdc9a','#efcb8b','#d9be8c','#bdb18e');
const yum=(A,W,H,q)=>{const B=new Float32Array(A.length),C=new Float32Array(A.length),n=2*q+1;for(let y=0;y<H;y++){let a=0;for(let x=-q;x<W;x++){if(x+q<W)a+=A[y*W+x+q];if(x-q-1>=0)a-=A[y*W+x-q-1];if(x>=0)B[y*W+x]=a/n}}for(let x=0;x<W;x++){let a=0;for(let y=-q;y<H;y++){if(y+q<H)a+=B[(y+q)*W+x];if(y-q-1>=0)a-=B[(y-q-1)*W+x];if(y>=0)C[y*W+x]=a/n}}return C};
// aralığa uzaklık: 1 kıyı, <1 içi. AR: [x,y,yarı en,yarı boy]
const ara=(AR,x,y,yum_=.42)=>{let m=9,k=null;for(const a of AR){const d=Math.hypot((x-a[0])/a[2],(y-a[1])/a[3])*(1+(pn(x/90+a[0],y/46,0,0,17)-.5)*yum_);if(d<m){m=d;k=a}}return[m,k]};
// sıralar: [taban y, boy, en, kaç tane, kayma]. Üst sıra en geride, alttaki öne biner
const SIRA=[[40,190,900,4,.2],[150,190,820,4,.55],[262,180,760,4,.05],[368,165,680,5,.6],[462,140,600,5,.25],[540,105,520,6,.7],[596,66,420,7,.1]];
function topaklar(AR,alt,W,s0){const L=[];SIRA.forEach(([y0,h0,w0,n,ka],si)=>{const y=y0+alt-604,ad=(W+700)/n;for(let k=0;k<n;k++){const s=s0+si*31+k*7,r=rng(s*13+5),x=-350+ad*(k+ka+r(-.12,.12)),h=h0*r(.8,1.2),w=w0*r(.85,1.2),P=[],tp=[r(-.55,-.2),r(-.05,.25),r(.3,.6)],te=[r(.5,.8),r(.75,1),r(.35,.65)],tg=[r(.22,.36),r(.26,.4),r(.2,.34)];
  const zarf=u=>{let e=.22;for(let i=0;i<3;i++)e=Math.max(e,te[i]*Math.exp(-(((u-tp[i])/tg[i])**2)));return e*Math.pow(Math.max(0,1-Math.abs(u)**2.6),.6)};
  const ek=(px,py,q,ya)=>{const[d,a]=ara(AR,px,py);if(a){if(d<1.02)return;const uz=(d-1)*Math.hypot(px-a[0],py-a[1])/d;q=Math.min(q,uz*1.0+4)}if(q>2.4)P.push([px,py,q,ya,r()])};
  for(let i=0;i<150;i++){const u=r(-.98,.98),e=zarf(u)*h*1.3,q=Math.max(6,h*r(.10,.27)*(.35+zarf(u)*.8)),v=Math.pow(r(),.8);ek(x+u*w/2,y-Math.max(0,e-q)*v,q,r(1.05,1.4))}
  for(let i=0;i<230;i++){const u=r(-.99,.99),e=zarf(u)*h*1.3,q=Math.max(4,h*r(.03,.09));ek(x+u*w/2,y-e+r(0,q*2.4),q,1.15)}
  L.push({y,h,x,w,P,s,si})}});
 // kıyı: her aralığın çevresine irili ufaklı topak; üstten sarkan iri, alttan yükselen kabarık. Düzgün elips kalmaz
 AR.forEach((a,n)=>{const r=rng(n*71+9),P=[],bu=Math.min(1,a[3]/90),N=Math.round(70+90*bu);for(let i=0;i<N;i++){const f=r(6.283),us=Math.sin(f)<0,k=pn(f*2.1+n*5,1,0,0,33),u=r(.0,.34)+(k-.5)*.30,q=(us?r(12,40):r(10,32))*(.45+.55*bu)*(.7+k*.7),d=1.10+u+q/Math.max(a[2],a[3]);let x=a[0]+Math.cos(f)*a[2]*d,y=a[1]+Math.sin(f)*(a[3]*d+q*.35);P.push([x,y,q,r(1.05,1.5),r()]);for(let j=0;j<3;j++)P.push([x+r(-1.2,1.2)*q,y+r(-.9,.7)*q,q*r(.35,.6),r(1,1.3),r()])}L.push({y:a[1]+a[3]*1.2,h:a[3]*2.2+60,x:a[0],w:a[2]*2+190,P,s:n+5,si:9,kiyi:1})});return L}
let onb={};
function gok(AR,gunes,W,ust,alt,o,t=0,sakin=[]){const H=alt-ust,w=Math.ceil(W/o),h=Math.ceil(H/o),c=new Float32Array(w*h*3),B=new Float32Array(w*h),an=JSON.stringify(AR)+alt,uf=alt-30;if(!onb[an])onb[an]=topaklar(AR,uf,W,3);const L=onb[an];
 // en arka: örtünün düz koyu altı; aralıkta parlak gök
 for(let j=0;j<h;j++)for(let i=0;i<w;i++){const x=i*o,y=j*o+ust,[d]=ara(AR,x,y,.30),q=by(i,j)-.5,gu=Math.hypot(x-gunes[0],(y-gunes[1])*1.15),ac=kis((1.16-d)/.05);B[j*w+i]=ac;let r=BR[kis(Math.floor(2.2+(y/uf)*2.2+(pn(x/300,y/60,0,0,5)-.5)*1.6+q*.8+4.6*kis(1-(d-1.05)/.42)**1.6),0,8)];if(ac>0){const ic=.10+.42*d*d,v=kis(Math.min(gu/620,ic)+(pn((x)/150,y/15,0,0,6)-.5)*(gu>330?.62:.18));const g=GK[kis(Math.floor(v*7+q*.9),0,6)];r=ac>.5?g:r}const n=(j*w+i)*3;c[n]=r[0];c[n+1]=r[1];c[n+2]=r[2]}
 const ev=t/TT;for(const b of L){const X0=Math.floor((b.x-b.w/2-70)/o),X1=Math.ceil((b.x+b.w/2+90)/o),Y0=Math.floor((b.y-b.h*(b.kiyi?1.9:1.6)-30-ust)/o),Y1=Math.ceil((b.y+b.h*.42-ust)/o),bw=X1-X0,bh=Y1-Y0,Z=new Float32Array(bw*bh);
  for(const[px,py,q0,ya,f]of b.P){const p=mod(ev+f,1),bu=sm(kis(p*3.2))*sm(kis((1-p)*3.2)),q=q0*(.35+.65*bu)/o;if(bu<.02)continue;const cx=(px+HIZ*TT*(p-.5)*bu**.5)/o-X0,cy=(py-ust)/o-Y0;for(let j=-q|0;j<=q;j++)for(let i=-q*ya|0;i<=q*ya;i++){const X=cx+i|0,Y=cy+j|0;if(X<0||Y<0||X>=bw||Y>=bh)continue;let d=(i/ya)**2+(j*(j>0?1.5:1))**2;if(d>q*q*1.2)continue;d=Math.sqrt(d)/q+(pn((px+i*o)/9,(py+j*o)/7,0,0,b.s)-.5)*.20;if(d>=1)continue;const z=(q*Math.sqrt(1-d*d)*.9+q*.25)*o*bu**.4;if(z>Z[Y*bw+X])Z[Y*bw+X]=z}}
  const k1=Math.max(1,3/o|0),k2=Math.max(3,b.h*.10/o|0),z1=yum(Z,bw,bh,k1),z2=yum(yum(Z,bw,bh,k2),bw,bh,k2),D=(A,X,Y,q)=>[(A[Y*bw+Math.min(bw-1,X+q)]-A[Y*bw+Math.max(0,X-q)])/(2*q*o),(A[Math.min(bh-1,Y+q)*bw+X]-A[Math.max(0,Y-q)*bw+X])/(2*q*o)],kal=b.kiyi?34:b.h*.24;
  for(let Y=Math.max(0,-Y0);Y<bh&&Y+Y0<h;Y++)for(let X=Math.max(0,-X0);X<bw&&X+X0<w;X++){const z=Z[Y*bw+X];if(!z)continue;const I=X+X0,J=Y+Y0,x=I*o,y=J*o+ust;let lx=gunes[0]-x,ly=gunes[1]-y;const l=Math.hypot(lx,ly)||1;lx/=l;ly/=l;const a1=D(z1,X,Y,k1),a2=D(z2,X,Y,Math.max(2,4/o|0)),n1=-(a1[0]*lx+a1[1]*ly),n2=-(a2[0]*lx+a2[1]*ly),us=a2[1],kn=kis(z2[Y*bw+X]/kal),al=kis((y-b.y+b.h*.55)/(b.h*.75)),yk=Math.exp(-l/420),[d,g]=ara(AR,x,y),pa=g?Math.exp(-Math.max(0,d-1)*Math.min(g[2],g[3]*2.4)/95):0;
   let S=(1-.45*al)*(.72+.28*Math.min(1,pa+yk));for(const[a,e,rx,ry]of sakin){const q=1-Math.hypot((x-a)/rx,(y-e)/ry);if(q>0)S=Math.min(S,1-.72*sm(kis(q*1.8)))}
   let v=.40+S*(Math.tanh(n1*1.1)*.085+Math.tanh(n2*1.5)*(.10+.20*yk+.14*pa)+kis(us*1.2,-.5,1)*.13-kn*.08)-al*.13+yk*.15+pa*.24*(1-kn*.55)+(y/uf)*.05;
   let r=BR[kis(Math.floor(v*10+(by(I,J)-.5)*.55+(pn(x/13,y/9,0,0,5)-.5)*.5*S),0,9)];
   // kıyı: güneşe dönük kenarın önü açıksa yanar
   const bos=q=>{const a=X+lx*q/o|0,e=Y+ly*q/o|0;return a<0||e<0||a>=bw||e>=bh||!Z[e*bw+a]},pr=(q)=>{const a=kis(I+lx*q/o|0,0,w-1),e=kis(J+ly*q/o|0,0,h-1);return B[e*w+a]};if(bos(3)){const m=Math.max(pr(5)*(.55+.45*yk),.13*S);r=karis(r,UC[yk>.45?0:yk>.18?1:2],Math.round(m*8)/8*.95)}else if(bos(8)){const m=Math.max(pr(10)*(.30+.35*yk),.04*S);r=karis(r,UC[1],Math.round(m*8)/8)}
   const er=b.kiyi?1:kis((b.y+b.h*.36-y)/(b.h*.34)+(pn(x/60,y/8,0,0,b.s+7)-.5)*.9);if(er<1&&by(I,J)>=er)continue;B[J*w+I]*=.0;const n=(J*w+I)*3;c[n]=r[0];c[n+1]=r[1];c[n+2]=r[2]}}
 return{c,w,h,o,ust}}
module.exports={gok};
