// Dikişsiz akan bulut: zarf (bulutun yeri) durur, topaklar rüzgârla akar. Bir döngüde her topak sağındaki topağın yerine
// geçer; bu yüzden döngü sonunda resim başa eşittir. f=0 iken renk.js/bulut ile aynı resmi verir.
module.exports=Q=>{const{noise,fbm,rng,kis,K,kt,isikKenar}=Q;
return function kur({w,h,s,m,gx,gy,x=960,y=540,n=120,erit=.62,kb=[.11,.27],D=70,yumusak=false}){const r=rng(s),BW=w|0,BH=h*2|0,TY=h*1.62,OX=x-w/2|0,OY=y-TY|0;
 const tp=[r(-.5,-.15),r(.1,.5),r(-.1,.2)],te=[r(.62,.86),r(.55,.9),r(.6,.74)],tg=[r(.34,.46),r(.32,.46),r(.5,.7)];const zarf=u=>{let e=.24*Math.pow(Math.max(0,1-u*u),.6);for(let k=0;k<3;k++)e=Math.max(e,te[k]*Math.exp(-(((u-tp[k])/tg[k])**2)));return e*Math.pow(Math.max(0,1-Math.abs(u)**3),.7)};
 const A=[],B=[];for(let k=0;k<n;k++){const u=r(-.94,.94),e=zarf(u)*h*1.25,Q=Math.max(7,h*r(kb[0],kb[1])*(.35+zarf(u)*.8)),q=Math.pow(r(),.75);A.push([BW/2+u*w/2,TY-Math.max(0,e-Q)*q,Q,k])}
 for(let k=0;k<n*1.6;k++){const u=r(-.96,.96),e=zarf(u)*h*1.25,Q=Math.max(5,h*r(.035,.09));B.push([BW/2+u*w/2,TY-e+r(0,Q*2.2),Q,k+500])}
 // eşleştirme: her topağın sağında, boyca ve yükseklikçe ona en yakın boş yer
 const esle=P=>{const S=P.map((_,i)=>i).sort((a,b)=>P[b][0]-P[a][0]),dolu=new Set(),L=[];for(const i of S){const a=P[i];let en=-1,b=95;for(let j=0;j<P.length;j++){if(dolu.has(j)||j==i)continue;const c=P[j],dx=c[0]-a[0];if(dx<D*.35||dx>D*1.9)continue;const q=Math.abs(dx-D)*.8+Math.abs(c[1]-a[1])*1.1+Math.abs(c[2]-a[2])*1.4;if(q<b){b=q;en=j}}if(en>=0){dolu.add(en);L.push([a,P[en]])}else L.push([a,[a[0]+D,a[1],0,a[3]]])}P.forEach((c,j)=>{if(!dolu.has(j))L.push([[c[0]-D,c[1],0,c[3]],c])});return L};
 const EA=esle(A),EB=esle(B),ZF=Float32Array.from({length:BW},(_,X)=>zarf(X/BW*2-1));
 // alt kenarın erime deseni de rüzgârla akar
 const FW=BW+2*D,FE=new Float32Array(FW*BH);for(let j=0;j<BH;j++)for(let i=0;i<FW;i++)FE[j*FW+i]=fbm((i-D+OX)/120,j/11,s+9,2)-.5;
 const yum=(A,q)=>{const B=new Float32Array(A.length);for(let Y=0;Y<BH;Y++){let a=0;for(let X=-q;X<BW;X++){if(X+q<BW)a+=A[Y*BW+X+q];if(X-q-1>=0)a-=A[Y*BW+X-q-1];if(X>=0)B[Y*BW+X]=a/(2*q+1)}}const D=new Float32Array(A.length);for(let X=0;X<BW;X++){let a=0;for(let Y=-q;Y<BH;Y++){if(Y+q<BH)a+=B[(Y+q)*BW+X];if(Y-q-1>=0)a-=B[(Y-q-1)*BW+X];if(Y>=0)D[Y*BW+X]=a/(2*q+1)}}return D};
 let lx=gx-x,ly=gy-(y-h*.5);const l=Math.hypot(lx,ly)||1;lx/=l;ly/=l;const g=(A,X,Y,q)=>[(A[Y*BW+Math.min(BW-1,X+q)]-A[Y*BW+Math.max(0,X-q)])/(2*q),(A[Math.min(BH-1,Y+q)*BW+X]-A[Math.max(0,Y-q)*BW+X])/(2*q)];
 return{BW,BH,OX,OY,ciz(f){const Z=new Float32Array(BW*BH),o=new K(BW,BH);
  const koy=([a,b])=>{const px=a[0]+(b[0]-a[0])*f;let py=a[1]+(b[1]-a[1])*f,Q=a[2]+(b[2]-a[2])*f;if(f>0){const u=px/BW*2-1,e=Math.abs(u)<1?zarf(u)*h*1.25:0;py=Math.max(py,TY-e);if(!a[2]||!b[2])Q=Math.min(Q,e*.8)}if(Q<1)return;for(let j=-Q|0;j<=Q;j++)for(let i=-Q*1.12|0;i<=Q*1.12;i++){const X=px+i|0,Y=py+j|0;if(X<0||Y<0||X>=BW||Y>=BH)continue;const t=Math.atan2(j,i),c=Math.cos(t)*2.2,e=Math.sin(t)*2.2;let N=noise(c+a[3],e+a[3],s);if(f>0&&b[3]!=a[3])N+=(noise(c+b[3],e+b[3],s)-N)*f;const d=Math.hypot(i/1.1,j)/(Q*(.9+.14*N));if(d>1)continue;const z=Q*.75*Math.sqrt(1-d*d)+Q*.35+6*Math.min(1,Q/7);if(z>Z[Y*BW+X])Z[Y*BW+X]=z}};
  for(let X=0;X<BW;X++){const e=ZF[X]*h*1.25*.86;for(let Y=TY-e|0;Y<TY+h*.12&&Y<BH;Y++)if(Y>=0)Z[Y*BW+X]=h*.17+Math.min(h*.12,(Y-TY+e)*.4)}
  EA.forEach(koy);EB.forEach(koy);const z1=yum(Z,3),q2=Math.max(8,h*.12|0),z2=yum(yum(Z,q2),q2);
  for(let Y=0;Y<BH;Y++)for(let X=0;X<BW;X++){if(!Z[Y*BW+X])continue;const[a,b]=g(z1,X,Y,2),[c,d]=g(z2,X,Y,4);const n1=-(a*lx+b*ly)/Math.sqrt(1+a*a+b*b),n2=-(c*lx+d*ly)/Math.sqrt(.35+c*c+d*d);const al=kis((Y-TY+h*.95)/(h*1.05));const ust=kis(1-(Y-(TY-ZF[X]*h*1.25))/(h*.34));const v=.5+n1*(.07+.17*ust)+n2*.3+((X/BW*2-1)*lx*.22)+ust*.16-al*al*.36;kt(o,X,Y,v,7,.55)}
  isikKenar(o,lx,ly,{w:2,koyu:0,ek:3});
  // yalnız tam örten kısım kalır (tavan() da böyle alır); yumusak: erime değeri o.q'da verilir, çizen karıştırır (ufuk bulutu)
  if(yumusak)o.q=new Float32Array(BW*BH);  const s0=D-Math.round(D*f),s1=s0+D;for(let j=0;j<BH;j++)for(let i=0;i<BW;i++){const k=j*BW+i;if(!o.b[k])continue;const F=FE[j*FW+i+s0],e=f>0?F+(FE[j*FW+i+s1]-F)*f:F;const q=(j-(TY-h*erit))/(h*erit*1.25)+e*.8;if(yumusak)o.q[k]=q;else if(q>0)o.b[k]=0}
  return o}}}};
