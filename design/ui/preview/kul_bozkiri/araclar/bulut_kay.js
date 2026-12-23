// Bütün hâlinde kayan bulut (v2). Resim bir kez çizilir, sonra yalnız kaydırılır; içi akmaz.
// Döngü kapansın diye bulut bir döngüde D piksel gider ve gerideki eşiyle değişir: eskinin ince kenarı buharlaşır, yeninin
// kalın gövdesi önce belirir. Kenar bulanık solmaz, basamaklı aşınır (yu: aşınma bandının kalınlığı). Oyunda buna gerek yok, doku sürekli kaydırılır.
module.exports=Q=>{const{noise,fbm,rng,kis,sm,K,sev,isikKenar}=Q,yg=q=>sm(kis(q));
function kur({w,h,s,m,gx,gy,x=960,y=540,n=120,erit=.62,kb=[.11,.27],ufuk=false}){const r=rng(s),BW=w|0,BH=h*2|0,TY=h*1.62,OX=x-w/2|0,OY=y-TY|0,Z=new Float32Array(BW*BH),o=new K(BW,BH);
 const tp=[r(-.5,-.15),r(.1,.5),r(-.1,.2)],te=[r(.62,.86),r(.55,.9),r(.6,.74)],tg=[r(.34,.46),r(.32,.46),r(.5,.7)];const zarf=u=>{if(u<=-1||u>=1)return 0;let e=.24*Math.pow(Math.max(0,1-u*u),.6);for(let k=0;k<3;k++)e=Math.max(e,te[k]*Math.exp(-(((u-tp[k])/tg[k])**2)));return e*Math.pow(Math.max(0,1-Math.abs(u)**3),.7)};
 const koy=(px,py,R,k)=>{for(let j=-R|0;j<=R;j++)for(let i=-R*1.12|0;i<=R*1.12;i++){const X=px+i|0,Y=py+j|0;if(X<0||Y<0||X>=BW||Y>=BH)continue;const c=Math.atan2(j,i),d=Math.hypot(i/1.1,j)/(R*(.9+.14*noise(Math.cos(c)*2.2+k,Math.sin(c)*2.2+k,s)));if(d>1)continue;const z=R*.75*Math.sqrt(1-d*d)+R*.35+6*Math.min(1,R/7);if(z>Z[Y*BW+X])Z[Y*BW+X]=z}};
 for(let X=0;X<BW;X++){const e=zarf(X/BW*2-1)*h*1.25*.86;for(let Y=TY-e|0;Y<TY+h*.12&&Y<BH;Y++)if(Y>=0)Z[Y*BW+X]=h*.17+Math.min(h*.12,(Y-TY+e)*.4)}
 for(let k=0;k<n;k++){const u=r(-.94,.94),e=zarf(u)*h*1.25,R=Math.max(7,h*r(kb[0],kb[1])*(.35+zarf(u)*.8)),q=Math.pow(r(),.75);koy(BW/2+u*w/2,TY-Math.max(0,e-R)*q,R,k)}
 if(!ufuk)for(let k=0;k<n*1.6;k++){const u=r(-.96,.96),e=zarf(u)*h*1.25,R=Math.max(5,h*r(.035,.09));koy(BW/2+u*w/2,TY-e+r(0,R*2.2),R,k+500)}
 // ufuk: sırta boncuk gibi dizilen küçük toplar yerine kümelenmiş, gövdeye gömülü orta topaklar ve onların omzundaki küçükler
 else{const O=[];for(let k=0;k<n*.75;k++){const u=r(-.95,.95),e=zarf(u)*h*1.25,R=Math.max(6,h*r(.07,.19)*(.45+zarf(u)*.75));if(noise(u*7+s,1,s+5)<.34)continue;const X=BW/2+u*w/2,Y=TY-e+R*r(.55,1.35);koy(X,Y,R,k+500);O.push([X,Y,R])}
  for(let k=0;k<O.length*2.2;k++){const p=O[Math.floor(r()*O.length)],a=r(.1,.9)*Math.PI,R=Math.max(4,p[2]*r(.28,.55));koy(p[0]+Math.cos(a)*(p[2]*1.12-R*.75),p[1]-Math.sin(a)*(p[2]*1.05-R*.75),R,k+900)}}
 const yum=(A,q)=>{const B=new Float32Array(A.length);for(let Y=0;Y<BH;Y++){let a=0;for(let X=-q;X<BW;X++){if(X+q<BW)a+=A[Y*BW+X+q];if(X-q-1>=0)a-=A[Y*BW+X-q-1];if(X>=0)B[Y*BW+X]=a/(2*q+1)}}const C=new Float32Array(A.length);for(let X=0;X<BW;X++){let a=0;for(let Y=-q;Y<BH;Y++){if(Y+q<BH)a+=B[(Y+q)*BW+X];if(Y-q-1>=0)a-=B[(Y-q-1)*BW+X];if(Y>=0)C[Y*BW+X]=a/(2*q+1)}}return C};
 let lx=gx-x,ly=gy-(y-h*.5);const l=Math.hypot(lx,ly)||1;lx/=l;ly/=l;const g=(A,X,Y,q)=>[(A[Y*BW+Math.min(BW-1,X+q)]-A[Y*BW+Math.max(0,X-q)])/(2*q),(A[Math.min(BH-1,Y+q)*BW+X]-A[Math.max(0,Y-q)*BW+X])/(2*q)],z1=yum(Z,3),q2=Math.max(8,h*.12|0),z2=yum(yum(Z,q2),q2),E=new Float32Array(BW*BH);
 for(let Y=0;Y<BH;Y++)for(let X=0;X<BW;X++){const k=Y*BW+X;if(!Z[k])continue;const[a,b]=g(z1,X,Y,2),[c,d]=g(z2,X,Y,4),n1=-(a*lx+b*ly)/Math.sqrt(1+a*a+b*b),n2=-(c*lx+d*ly)/Math.sqrt(.35+c*c+d*d),al=kis((Y-TY+h*.95)/(h*1.05)),ust=kis(1-(Y-(TY-zarf(X/BW*2-1)*h*1.25))/(h*.34));
  o.koy(X,Y,sev(X,Y,.5+n1*(.07+.17*ust)+n2*.3+((X/BW*2-1)*lx*.22)+ust*.16-al*al*.36,7,.55));E[k]=(Y-(TY-h*erit))/(h*erit*1.25)+(fbm((X+OX)/120,Y/11,s+9,2)-.5)*.8}
 isikKenar(o,lx,ly,{w:2,koyu:0,ek:3});
 // G: örtme gücü (0..1), S: kalınlık sırası (kenar ve ince şerit küçük, gövde büyük)
 const G=new Float32Array(BW*BH),V=new Float32Array(BW*BH);for(let k=0;k<G.length;k++)if(o.b[k]){const kn=kis((1-Math.abs((k%BW)/BW*2-1))*9-.1);G[k]=ufuk?kis(1-E[k])*sm(kn):E[k]>0?0:1;V[k]=G[k]>.35?1:0}
 const Y1=yum(yum(V,ufuk?9:16),ufuk?9:16),SR=new Float32Array(BW*BH);for(let Y=0;Y<BH;Y++)for(let X=0;X<BW;X++){const k=Y*BW+X;if(G[k])SR[k]=kis(kis((Y1[k]-.25)/.7)*.72+((noise(X/44,Y/15,s+60)*.7+noise(X/15,Y/7,s+61)*.3)-.5)*.42+.14)}
 return{OX,OY,w:BW,h:BH,b:o.b,G,S:SR}}
 // t anındaki kopyalar: [{kay, a(k): örtme gücü}] ; F: değişme süresi, tau: değişmenin başladığı an
 const kopya=(B,t,{T,D,F,tau,yu:YU=.12})=>{const u=(((t-tau)/T)%1+1)%1,x0=D*u-D/2,p=u*T/F;if(p>=1)return[{kay:Math.round(x0),a:k=>B.G[k]}];const pe=kis((p-.2)/.8)*(1+YU),py=kis(p/.7)*(1+YU);
  return[{kay:Math.round(x0),a:k=>B.G[k]*yg((py-1+B.S[k])/YU)},{kay:Math.round(x0+D),a:k=>B.G[k]*(1-yg((pe-B.S[k])/YU))}]};
 return{kur,kopya}};
