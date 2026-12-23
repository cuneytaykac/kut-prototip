// Hacim: derinlik tamponlu küçük çizici. Nesne üç boyutlu kurulur; ışık, düşen gölge, kuytu ve parlak kenar
// hesaplanır, sonra az tonlu piksel sanatına basamaklanır. x sağa, y yukarı, z bakana doğru.
const X=require('./renk.js');const{noise,fbm,hash,rng,kis,karis,R,by}=X;
const nrm=v=>{const n=Math.hypot(v[0],v[1],v[2])||1;return[v[0]/n,v[1]/n,v[2]/n]};
const cik=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]],top=(a,b)=>[a[0]+b[0],a[1]+b[1],a[2]+b[2]],kat=(a,k)=>[a[0]*k,a[1]*k,a[2]*k];
const capraz=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],nokta=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
const ara=(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t];
// malzeme numaraları
const M={AHSAP:1,KECE:2,TAS:3,DEMIR:4,IS:5,IP:6,KUL:7,KIL:8,KIRIK:9,SUS:10,DERI:11,TOPRAK:12};
class Hacim{
 constructor(w,h,ox,oy,egim=0){this.w=w|0;this.h=h|0;this.ox=ox===undefined?w/2:ox;this.oy=oy===undefined?h-4:oy;const n=this.w*this.h;this.z=new Float32Array(n).fill(-1e9);this.n=new Float32Array(n*3);this.m=new Uint8Array(n);this.a=new Float32Array(n);this.c=Math.cos(egim);this.s=Math.sin(egim);this.D=null}
 // yerleştirme: nesne döndürmesi (D: 3 satır + öteleme), sonra bakış eğimi
 don(v,yon=0){const d=this.D;let[x,y,z]=v;if(d){const q=[d[0]*x+d[1]*y+d[2]*z,d[3]*x+d[4]*y+d[5]*z,d[6]*x+d[7]*y+d[8]*z];x=q[0]+(yon?0:d[9]);y=q[1]+(yon?0:d[10]);z=q[2]+(yon?0:d[11])}return[x,y*this.c-z*this.s,z*this.c+y*this.s]}
 yer(rz=0,ry=0,rx=0,t=[0,0,0]){const a=Math.cos(rz),b=Math.sin(rz),c=Math.cos(ry),d=Math.sin(ry),e=Math.cos(rx),f=Math.sin(rx);// Rz*Ry*Rx
  this.D=[a*c,a*d*f-b*e,a*d*e+b*f,b*c,b*d*f+a*e,b*d*e-a*f,-d,c*f,c*e,...t];return this}
 px(x,y,z,nx,ny,nz,m,a){if(x<0||y<0||x>=this.w||y>=this.h)return;const i=y*this.w+x;if(z<=this.z[i])return;this.z[i]=z;this.n[i*3]=nx;this.n[i*3+1]=ny;this.n[i*3+2]=nz;this.m[i]=m;this.a[i]=a||0}
 // çubuk; dis: ucu kırık (kıymıklı) mı; doku(t,s): açıklık farkı
 boru(A,B,ra,rb,m,{doku,kirik=0,s:sd=1,bas=0}={}){const a=this.don(A),b=this.don(B),dx=b[0]-a[0],dy=b[1]-a[1],L=Math.hypot(dx,dy)||.01,ux=dx/L,uy=dy/L,Q=Math.max(ra,rb)+1,T=this;const x0=Math.floor(Math.min(a[0],b[0])-Q+this.ox),x1=Math.ceil(Math.max(a[0],b[0])+Q+this.ox),y0=Math.floor(this.oy-Math.max(a[1],b[1])-Q),y1=Math.ceil(this.oy-Math.min(a[1],b[1])+Q);
  for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++){const px=x+.5-this.ox-a[0],py=this.oy-y-.5-a[1];let t=(px*ux+py*uy)/L;const u=-px*uy+py*ux;let r=ra+(rb-ra)*kis(t);const s=u/r;if(Math.abs(s)>1){if(r>=.75||Math.abs(u)>.75)continue}
   if(t<0){if(!bas||Math.hypot(t*L,u)>r)continue;t=0}if(t>1||kirik&&(1-t)*L<kirik*noise(s*2.6+9,sd,31)*1.6-1){if(kirik||Math.hypot((t-1)*L,u)>r)continue;t=1}
   const q=kis(s,-1,1),nz=Math.sqrt(1-q*q);T.px(x,y,a[2]+(b[2]-a[2])*t+r*nz,-uy*q,ux*q,nz,m,doku?doku(t*L,q):r>2.4?(noise(t*L/14,q*3+sd*7,sd)-.5)*.5:0)}}
 ucgen(p,q,r,m,o={}){this._uc(this.don(p),this.don(q),this.don(r),m,o)}
 _uc(p,q,r,m,{N,uv,al,sil}={}){const e1=cik(q,p),e2=cik(r,p);let n=nrm(capraz(e1,e2));if(n[2]<0)n=kat(n,-1);const X0=[p,q,r].map(v=>[v[0]+this.ox,this.oy-v[1]]);const d=(X0[1][0]-X0[0][0])*(X0[2][1]-X0[0][1])-(X0[2][0]-X0[0][0])*(X0[1][1]-X0[0][1]);if(Math.abs(d)<1e-6)return;
  const x0=Math.max(0,Math.floor(Math.min(X0[0][0],X0[1][0],X0[2][0]))),x1=Math.min(this.w-1,Math.ceil(Math.max(X0[0][0],X0[1][0],X0[2][0]))),y0=Math.max(0,Math.floor(Math.min(X0[0][1],X0[1][1],X0[2][1]))),y1=Math.min(this.h-1,Math.ceil(Math.max(X0[0][1],X0[1][1],X0[2][1])));
  for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++){const fx=x+.5,fy=y+.5;const b=((fx-X0[0][0])*(X0[2][1]-X0[0][1])-(X0[2][0]-X0[0][0])*(fy-X0[0][1]))/d,c=((X0[1][0]-X0[0][0])*(fy-X0[0][1])-(fx-X0[0][0])*(X0[1][1]-X0[0][1]))/d,a=1-b-c;if(a<-.002||b<-.002||c<-.002)continue;let U=0,V=0;if(uv){U=uv[0][0]*a+uv[1][0]*b+uv[2][0]*c;V=uv[0][1]*a+uv[1][1]*b+uv[2][1]*c;if(sil&&sil(U,V))continue}
   let nn=n;if(N){nn=nrm([N[0][0]*a+N[1][0]*b+N[2][0]*c,N[0][1]*a+N[1][1]*b+N[2][1]*c,N[0][2]*a+N[1][2]*b+N[2][2]*c]);if(nn[2]<0)nn=kat(nn,-1)}
   let al_=al?al(U,V,x,y):0,mm=m;if(Array.isArray(al_)){mm=al_[1];al_=al_[0]}this.px(x,y,p[2]*a+q[2]*b+r[2]*c,nn[0],nn[1],nn[2],mm,al_)}}
 // yüzey: f(u,v)->nokta; yumuşak normal; sil(u,v) deliği, al(u,v) açıklık farkı ya da [fark, malzeme]
 yuzey(f,nu,nv,m,{sil,al,duz=false,u0=0,u1=1,v0=0,v1=1}={}){const P=[],N=[];for(let j=0;j<=nv;j++)for(let i=0;i<=nu;i++)P.push(this.don(f(u0+(u1-u0)*i/nu,v0+(v1-v0)*j/nv)));const at=(i,j)=>P[kis(j,0,nv)*(nu+1)+kis(i,0,nu)];
  for(let j=0;j<=nv;j++)for(let i=0;i<=nu;i++)N.push(nrm(capraz(cik(at(i+1,j),at(i-1,j)),cik(at(i,j+1),at(i,j-1)))));
  for(let j=0;j<nv;j++)for(let i=0;i<nu;i++){const k=[j*(nu+1)+i,j*(nu+1)+i+1,(j+1)*(nu+1)+i,(j+1)*(nu+1)+i+1],uv=k.map(q=>[u0+(u1-u0)*(q%(nu+1))/nu,v0+(v1-v0)*Math.floor(q/(nu+1))/nv]);for(const t of[[0,1,2],[1,3,2]])this._uc(P[k[t[0]]],P[k[t[1]]],P[k[t[2]]],m,{N:duz?null:t.map(q=>N[k[q]]),uv:t.map(q=>uv[q]),sil,al})}}
 levha(o,eu,ev,m,op={}){this.yuzey((u,v)=>top(o,top(kat(eu,u),kat(ev,v))),1,1,m,{duz:true,u0:-1,u1:1,v0:-1,v1:1,...op})}
 kutu(o,a,b,c,m,op={}){for(const[p,q,r]of[[a,b,c],[b,c,a],[c,a,b]])for(const s of[1,-1])this.levha(top(o,kat(r,s)),p,q,m,op)}
 // piksel yüzeyi: f(x,y) -> [z, malzeme, açıklık] ; normal derinlikten gelir
 kabart(f,x0,y0,x1,y1){const w=Math.ceil(x1-x0),h=Math.ceil(y1-y0),Z=new Float32Array((w+2)*(h+2)).fill(-1e8),I=[];for(let j=0;j<h+2;j++)for(let i=0;i<w+2;i++){const q=f(x0+i-1,y0+j-1);I.push(q);if(q)Z[j*(w+2)+i]=q[0]}
  for(let j=1;j<=h;j++)for(let i=1;i<=w;i++){const k=j*(w+2)+i,q=I[k];if(!q)continue;const g=(a,b)=>{const A=Z[k-a]<-1e7?Z[k]-2:Z[k-a],B=Z[k+a]<-1e7?Z[k]-2:Z[k+a];return kis((B-A)/2,-3,3)};const n=nrm([-g(1),-g(w+2),1]);// j yukarı doğru
   this.px(Math.round(x0+i-1+this.ox),Math.round(this.oy-(y0+j-1)),q[0],n[0],n[1],n[2],q[1],q[2])}}
}
// malzeme rengi: g gölge rampası, i ışık rampası, k parlak kenar, c koyu çizgi
const mlz=(g,i,k,c,n=[5,5])=>({g:X.rampa(g,n[0]),i:X.rampa(i,n[1]),k:R(k),c:R(c||g[0])});
const mlzPus=(m,c,t)=>({g:m.g.map(q=>karis(q,c,t)),i:m.i.map(q=>karis(q,c,t)),k:karis(m.k,c,t*.8),c:karis(m.c,c,t)});
const pusla=(P,c,t)=>Object.fromEntries(Object.entries(P).map(([k,m])=>[k,mlzPus(m,c,t)]));
// boya: tamponu renkli küçük resme çevirir
function boya(H,o){const{L:L0,mlz:P,dolgu=[-.35,.75,.55],golge=90,ao=1,ort=.42,dg=.42,isik=1,esik=.1,rim=2,rimEsik=7,rimAz=.18,lamba=[],cizgi=1,temiz=2,gur=.55,ek=null,yuz=0,rimUst=null,sar=0,aoR=[3,7,14,26]}=o;const{w,h,z,n,m,a}=H,L=nrm(L0),F=nrm(dolgu),N=w*h,K=new Uint8Array(N),D=new Uint8ClampedArray(N*4);const ln=Math.hypot(L[0],L[1])||1,lx=L[0]/ln,ly=-L[1]/ln;
 const Z=(x,y)=>{if(sar){x=x<0?0:x>=w?w-1:x;y=y>=h?h-1:y}return x<0||y<0||x>=w||y>=h?-1e9:z[y*w+x]};
 const ORN=[];aoR.forEach((r,k)=>{for(let q=0;q<6;q++){const t=q/6*6.283+k*.5;ORN.push([Math.round(Math.cos(t)*r),Math.round(Math.sin(t)*r),r])}});
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=y*w+x;if(!m[i])continue;const nx=n[i*3],ny=n[i*3+1],nz=n[i*3+2],z0=z[i];let lit=(nx*L[0]+ny*L[1]+nz*L[2])*isik;
  if(lit>0&&golge){const G=ln>.05?1:0;for(let k=2;k<golge&&G;k+=k<16?1:2){const q=Z(Math.round(x+lx*k),Math.round(y+ly*k)),t=z0+L[2]/ln*k+1.2;if(q>t&&q<t+240){lit=0;break}}}else if(lit<0)lit=0;
  let oc=0;if(ao){for(const[dx,dy,r]of ORN){const q=Z(x+dx,y+dy);if(q<-1e8)continue;const d=(q-z0-1)/r;if(d>0)oc+=d>2.6?Math.max(0,1-(d-2.6)*.4)*.5:Math.min(1,d)}oc=oc/ORN.length*ao*1.5}
  let am=ort+dg*(nx*F[0]+ny*F[1]+nz*F[2])-oc*.62+a[i]*.42;let lm=0,li=0;for(const p of lamba){const dx=p.x-(x-H.ox),dy=p.y-(H.oy-y),dz=p.z-z0,d=Math.hypot(dx,dy,dz);const v=Math.max(0,(nx*dx+ny*dy+nz*dz)/d*.9+.1)*p.g/(1+(d/p.r)**2)*(1-Math.min(1,oc*.7));if(v>lm)lm=v}
  if(lm>lit){lit=lm;li=1}const m0=P[m[i]],ng=m0.g.length,ni=m0.i.length,X0=x+(o.tx||0),Y0=y+(o.ty||0),g=((by(X0,Y0)-.5)*.25+(noise(X0/3.4,Y0/2.7,5)-.5)*1.1)*gur;let v=lit+a[i]*.2*Math.min(1,lit*3)-oc*.22;
  if(ek){const e=ek(x-H.ox,H.oy-y,lit,am);if(e){v=e[0];am=e[1]}}
  let c;if(v>esik+g*.05)c=8+kis(Math.floor((v-esik)/(1-esik)*1.12*ni+g*.8),0,ni-1);else c=kis(Math.floor(kis(am)*ng+g*.8),0,ng-1);K[i]=c+1}
 if(yuz){const S=K.slice(),nl=i=>n[i*3]*(L[0]*.6+F[0]*.4)+n[i*3+1]*(L[1]*.6+F[1]*.4)+n[i*3+2]*.2;const ax=Math.round(lx)||(F[0]<0?-1:1),ay=Math.round(ly);for(let y=1;y<h-1;y++)for(let x=1;x<w-1;x++){const i=y*w+x;if(!S[i])continue;const j=(y-ay)*w+x-ax;if(!S[j]||m[j]!==m[i]||Math.abs(z[j]-z[i])>5)continue;if(nl(i)-nl(j)>.22){const c=S[i]-1,m0=P[m[i]];K[i]=1+(c>=8?Math.min(8+m0.i.length-1,c+1):Math.min(m0.g.length-1,c+1))}}}
 // tek kalan pikselleri komşusuna kat: temiz kütle
 for(let t=0;t<temiz;t++){const S=K.slice();for(let y=1;y<h-1;y++)for(let x=1;x<w-1;x++){const i=y*w+x,c=S[i];if(!c)continue;let ayni=0;const say={};for(let dy=-1;dy<2;dy++)for(let dx=-1;dx<2;dx++){if(!dx&&!dy)continue;const j=i+dy*w+dx,q=S[j];if(!q||m[j]!==m[i])continue;if(q===c)ayni++;say[q]=(say[q]||0)+1}if(ayni<=(t?2:3)){let en=c,b=ayni;for(const q in say)if(say[q]>b){b=say[q];en=+q}K[i]=en}}}
 // kenarlar
 const rx=Math.round(lx*rim),ry=Math.round(ly*rim);
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=y*w+x;if(!K[i])continue;const m0=P[m[i]],k=K[i]-1;let c=k>=8?m0.i[k-8]:m0.g[k];const z0=z[i];
  if(rim){const q=Z(x+rx,y+ry),q1=Z(x+Math.round(lx),y+Math.round(ly));if(q<z0-rimEsik&&noise(x/19,y/19,77)>(rimUst!==null&&H.oy-y<rimUst?9:rimAz)){c=q1<z0-rimEsik||rim<2?m0.k:karis(c,m0.k,.55)}
   else if(cizgi&&Z(x-Math.round(lx*1.3),y-Math.round(ly*1.3))<z0-rimEsik)c=k>=8?m0.i[0]:m0.c}
  D[i*4]=c[0];D[i*4+1]=c[1];D[i*4+2]=c[2];D[i*4+3]=255}
 return{w,h,d:D,ox:H.ox,oy:H.oy,z,m}}
module.exports={...X,nrm,cik,top,kat,capraz,nokta,ara,MZ:M,Hacim,mlz,mlzPus,puslaM:pusla,boya};
