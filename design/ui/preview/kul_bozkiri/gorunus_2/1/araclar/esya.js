// node esya.js [ad...]: süs heykeller, kırılanlar, ayaklar, sahanlıklar, çadır, ot, kül, köz, toprağın içindekiler.
// Hepsi aynı kaya, aynı ahşap, aynı keçe ve aynı ışıktan çıkar (isik.js).
const I=require('./isik.js'),K=require('./kaya.js'),B=require('./h/oba.js'),{Hacim,MZ:M,Tuval,noise,fbm,rng,hash,kis,sm,karis,R,by,mlz,mod,PL,nes,birik,kulle,altKes,teslim,D}=I;
const g=(d,w)=>Math.exp(-(d*d)/(w*w)),YK=R(PL.kaya.c),YI=R('#33211f'),AC=R(PL.taze.i[2]);
// ---- yarık: parça kırık bir çizgi boyunca gerçekten kayar; arası derin ve koyu, güneşe bakan dudağı taze kaya
function yar(b,P,yon,[dx0,dy0],[dx1,dy1],s=1){const r=rng(s*31+7),w=b.w,h=b.h,n=new Uint8ClampedArray(b.d.length),u=yon=='x'?h:w,c=new Float32Array(u).fill(NaN),k=yon=='x'?[1,0]:[0,1];
 P=P.slice().sort((p,q)=>p[k[0]]-q[k[0]]);const Q=[];for(let i=0;i<P.length-1;i++){const A=P[i],Z=P[i+1],m=Math.max(1,Math.round((Z[k[0]]-A[k[0]])/r(6,10)));for(let j=0;j<m;j++)Q.push([A[k[0]]+(Z[k[0]]-A[k[0]])*j/m,A[k[1]]+(Z[k[1]]-A[k[1]])*j/m+(j?r(-3.6,3.6):0)])}Q.push([P[P.length-1][k[0]],P[P.length-1][k[1]]]);
 let j=0;const q0=Q[0][0],q1=Q[Q.length-1][0];for(let v=Math.ceil(q0);v<=q1&&v<u;v++){while(j<Q.length-2&&v>Q[j+1][0])j++;const f=(v-Q[j][0])/Math.max(.01,Q[j+1][0]-Q[j][0]);if(v>=0)c[v]=Q[j][1]+(Q[j+1][1]-Q[j][1])*f+(hash(v>>1,s,3)-.5)*1.6}
 const kay=v=>{const t=kis((v-q0)/(q1-q0));return[Math.round(dx0+(dx1-dx0)*t),Math.round(dy0+(dy1-dy0)*t)]},ic=(x,y)=>{const v=yon=='x'?y:x,o=yon=='x'?x:y;if(v<q0||v>q1||isNaN(c[v]))return false;return yon=='x'?o>c[v]:o<c[v]},cp=(i,o)=>{for(let e=0;e<4;e++)n[o+e]=b.d[i+e]},M_=new Uint8Array(w*h);
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;if(b.d[i+3]&&!ic(x,y)){cp(i,i);M_[y*w+x]=1}}
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const v=yon=='x'?y:x,[dx,dy]=kay(v),X=x-dx,Y=y-dy;if(X<0||Y<0||X>=w||Y>=h||!ic(X,Y))continue;const i=(Y*w+X)*4;if(b.d[i+3]){cp(i,(y*w+x)*4);M_[y*w+x]=2}}
 for(let v=Math.max(0,Math.ceil(q0));v<=q1&&v<u;v++){if(isNaN(c[v]))continue;const o=Math.round(c[v]),at=z=>yon=='x'?(v*w+z):(z*w+v),mx=yon=='x'?w:h,[dx,dy]=kay(v),ac=yon=='x'?dx:-dy;for(let e=-3;e<=Math.abs(ac)+3;e++){const Z=yon=='x'?o+e:o-e;if(Z<1||Z>=mx-1||M_[at(Z)])continue;let on=0,ar=0;for(let q=1;q<=Math.abs(ac)+5;q++){if(Z-q>=0&&M_[at(Z-q)])on=1;if(Z+q<mx&&M_[at(Z+q)])ar=1}if(!on||!ar)continue;const yq=yon=='x'?v:Z,ust=b.d[(Math.max(0,yq-3)*w+(yon=='x'?Z:v))*4+3];if(!ust&&yon=='x')continue;const i=at(Z)*4;for(let q=0;q<3;q++)n[i+q]=YK[q];n[i+3]=255;M_[at(Z)]=3}}
 for(let y=1;y<h-1;y++)for(let x=1;x<w-1;x++){const i=y*w+x;if(M_[i]==3){const ad=yon=='x'?1:w;let A=0,Z=0;while(A<9&&M_[i-ad*(A+1)]==3)A++;while(Z<9&&M_[i+ad*(Z+1)]==3)Z++;if(A==0||(A==1&&A+Z>4))for(let q=0;q<3;q++)n[i*4+q]=YI[q]}
  else if(M_[i]&&(M_[i-1]==3||M_[i-w]==3||(M_[i-2]==3&&hash(x>>1,y>>1,s)<.6))&&hash(x>>1,y>>1,s+1)<.86){for(let q=0;q<3;q++)n[i*4+q]+=(AC[q]-n[i*4+q])*.55}
  else if(M_[i]&&(M_[i+1]==3||M_[i+w]==3))for(let q=0;q<3;q++)n[i*4+q]+=(YI[q]-n[i*4+q])*.55}
 b.d.set(n);return b}
function kil(b,P,s=1){const r=rng(s*13+3);for(let i=0;i<P.length-1;i++){const A=P[i],Z=P[i+1],n=Math.max(2,Math.round(Math.hypot(Z[0]-A[0],Z[1]-A[1])/6));let p=A;for(let j=1;j<=n;j++){const q=[A[0]+(Z[0]-A[0])*j/n+(j<n?r(-2.4,2.4):0),A[1]+(Z[1]-A[1])*j/n+(j<n?r(-2.4,2.4):0)],m=Math.ceil(Math.hypot(q[0]-p[0],q[1]-p[1])*1.5);for(let e=0;e<=m;e++){const x=Math.round(p[0]+(q[0]-p[0])*e/m),y=Math.round(p[1]+(q[1]-p[1])*e/m);for(const[dx,dy,c,a]of[[0,0,YK,.9],[1,1,AC,.35]]){const o=((y+dy)*b.w+x+dx)*4;if(b.d[o+3])for(let f=0;f<3;f++)b.d[o+f]+=(c[f]-b.d[o+f])*a}}p=q}}return b}
// yere düşmüş kırıklar: küçük, köşeli, aynı kaya
const parca=(t,x,y,s,n,en,m=PL.kaya,mz=M.TAS)=>{const r=rng(s);for(let k=0;k<n;k++){const px=x+r(-en,en),py=y+r(0,4),w=r(3,8),H=new Hacim(40,30,20,24,.1);B.tasTop(H,[0,w*.4,0],w,w*r(.5,.75),w*.7,k+s,mz);t.res(altKes(nes(H,{rim:1,rimEsik:2,golge:0,temiz:1}),1),px,py)}};
const kayaTop=(H,[x0,y0,z0],a,b,c,s,ek=0)=>{// ortak kayadan kesilmiş köşeli kütle: yüzeyi duvarın yüzeyi
 const r=rng(s),P=[];for(let i=0;i<9;i++){const t=(i+r(-.3,.3))/9*6.283,q=r(.74,.98);P.push([Math.cos(t),Math.sin(t),q,r(.55,1.1)])}
 const e1=r(-.35,.35),e2=r(-.2,.45);H.kabart((x,y)=>{const u=(x-x0)/a,v=(y-y0)/b;let m=9;for(const p of P)m=Math.min(m,(p[2]-p[0]*u-p[1]*v)*p[3]);if(m<=0)return null;const q=K.kaya(x*1.15+s*317,900-y*1.15+s*131,0),z=Math.min(m*2.1,.62+e1*u+e2*v,.70-e1*u*1.4+.2*v);return[z0+z*c+q[0]*.16,M.TAS,q[2]*.7+ek]},x0-a-2,y0-b-2,x0+a+2,y0+b+2)};
function kirik(ad,T,S,s,Kl=[],[W,Hh,ax,ay]=[260,190,130,150],kx=1){const H=new Hacim(W,Hh,ax,ay,.08);for(const[x,y,z,a,b,c,k]of T)kayaTop(H,[x,y,z],a,b,c,k);const b=altKes(nes(H,{rimEsik:6}),2),N=P=>P.map(([x,y])=>[x+ax,ay-y]);for(const[P,yon,a,e]of S)yar(b,N(P),yon,a,e,s+yon.length);for(const P of Kl)kil(b,N(P),s);kulle(b,5,s);altKes(b,2);const t=new Tuval(W,Hh);t.res(b,ax,ay);birik(t,ax-6,ay+2,46*kx,62*kx,6,s);parca(t,ax,ay+3,s,6,58*kx);console.log(ad,teslim(t,ad,ax,ay))}
// ---- kağnı tekeri: önden; ispit halkası, dört tahta, iki yarımay oyuk, göbek. Uzaktaki kağnıların tekeriyle aynı yapım
const tekerF=(RY=71,CY=53,eg2=-.16)=>{const KA=.97,ce=Math.cos(eg2),se=Math.sin(eg2),EK=[.35,1.42,2.5,3.6,4.65,5.75],oyuk=(u,v)=>Math.hypot((Math.abs(u)-31)*1.55,v*.72)<14.5&&Math.abs(u)>23;return(x,y)=>{const X=x/KA,Yy=y-CY,d=Math.hypot(X,Yy),kn=RY+(noise(Math.atan2(Yy,X)*4+9,2,5)-.5)*1.6;if(d>kn)return null;const u=X*ce+Yy*se,v=-X*se+Yy*ce;
  if(d<19){if(d<7.5)return[27-(d>6?3:0),.10+(Math.abs(d-4)<.8?-.35:0)];if(d<9.2)return[17,-.55];return[14+7*Math.sqrt(Math.max(0,1-((d-13.5)/6)**2)),.22]}
  if(d>57){let z=7+2.2*(1-((d-64)/7.5)**2),al=.16+(noise(Math.atan2(Yy,X)*9,d/5,7)-.5)*.16;if(d<58.6)return[3,-.5];const t=Math.atan2(Yy,X)+Math.PI;for(const e of EK)if(Math.abs(t-e)*d<1.5)return[2,-.5];for(const e of EK){const m=(e+.52)%6.283;if(Math.hypot((t-m)*d,d-64)<2.3)return[z+2.4,-.62]}return[z,al]}
  if(oyuk(u,v))return null;const ta=Math.floor((v+80)/26.5),ar=(v+80)%26.5,kay=[0,.05,-.07,.03,-.03,.04][ta%6];if(ar<1.7)return[-3.5,-.6];return[(noise(ta*3+1,1,2)-.5)*1.6,-.06+kay+(noise(u/26,v/2.6,ta+4)-.5)*.34+(d>53?-.16:0)+(d<24?-.14:0)]}};
const halat=(H,x,y,z,en,n,eg=1.6,kal=2.3)=>{for(let j=0;j<n;j++){const yy=y+(j-(n-1)/2)*4.1;H.boru([x-en,yy-eg,z],[x+en,yy+eg,z],kal,kal,M.IP,{s:j+3,doku:t=>((t/3.1)%1<.35?-.42:.12)})}},sarkan=(H,x,y,z,L,s)=>{let p=[x,y,z];for(let i=1;i<=6;i++){const q=[x+Math.sin(i*.8+s)*2.6+i*.7,y-L*i/6,z];H.boru(p,q,1.7,1.5,M.IP,{doku:t=>((t/3)%1<.4?-.35:.1)});p=q}for(let k=-2;k<=2;k++)H.boru(p,[p[0]+k*1.5,p[1]-7,z],.9,.7,M.IP)};
const agac=s=>(t,q)=>(noise(t/30,q*2.8+s*5,s)-.5)*.55+(noise(t/9,q*5,s+3)>.82?-.24:0);
// tahta sahanlık: kirişe oturan döşeme. Tahtaların ucu bize bakar; ikisi kırık, biri eksik
function sahanlik(n,s){const G=n*64,H=new Hacim(G+80,120,G/2+40,30,.12),r=rng(s),p=[];let x=-G/2-5;while(x<G/2+3){const w=r(14,19);p.push([x,Math.min(w,G/2+5-x)]);x+=w+1.4}
 for(const y of[-21])H.boru([-G/2+6,y,12],[G/2-4,y,12],8.5,8,M.AHSAP,{s:3,bas:1,doku:agac(s)});H.boru([-G/2+2,-21,-26],[G/2,-21,-26],8,8,M.AHSAP,{s:5});
 p.forEach(([a,w],i)=>{if(w<5)return;const eksik=i==(p.length*.7|0),y=-5+r(-.8,1),kisa=i%5==2?9:0;if(eksik){H.kutu([a+w/2,y-1,-24],[w/2,0,0],[0,4.4,0],[0,0,16],M.AHSAP,{al:()=>-.3});return}H.kutu([a+w/2,y,-4-kisa/2],[w/2,r(-.5,.5),0],[0,5,0],[0,0,34-kisa],M.AHSAP,{al:(u,v)=>(noise(u*5+i*7,v*4,i+s)-.5)*.5+(hash(i,s)-.5)*.22})});
 for(const q of[-G/2+20,G/2-22])halat(H,q,-19,21,6.5,5,1.2);const b=nes(H,{rimEsik:5});kulle(b,3,s);const t=new Tuval(G+80,120);t.res(b,G/2+40,30);
 birik(t,30+G*.16,24,14,34,5,s+3);return[t,40,30-1]}
const is={
heykel(){const k=(ad,f,pus=.42)=>{const t=new Tuval(330,330);f(t,150,290,pus);console.log(ad,teslim(t,ad,150,290))};const mz={...I.MZL,[M.SUS]:I.MZL[M.TAS]},ns=(H,p)=>nes(H,{pus:p,rim:1});
 const kes=(t,y)=>{for(let j=y+2;j<330;j++)for(let i=0;i<330;i++)t.d[(j*330+i)*4+3]=0};
 k('balbal_1',(t,x,y,p)=>{t.res(altKes(ns(B.balbal(.86,{s:4,eg:.15}),p)),x,y);birik(t,x+2,y,44,78,13,4,{pus:p})});
 k('balbal_2',(t,x,y,p)=>{t.res(ns(B.balbal(.92,{s:9,eg:-.20}),p),x+14,y+92);kes(t,y);birik(t,x+6,y,56,92,22,9,{pus:p})});
 k('balbal_3',(t,x,y,p)=>{const b=ns(B.balbal(.95,{s:6,eg:-.07}),p);for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++)if(b.oy-j>126+(i-b.ox)*.55+(noise(i/7,3,2)-.5)*12)b.d[(j*b.w+i)*4+3]=0;// başı kopmuş, yanına düşmüş
  t.res(altKes(b),x,y);const H=new Hacim(80,80,40,60,0);kayaTop(H,[0,17,0],21,19,16,77);t.res(altKes(ns(H,p),1),x+66,y);birik(t,x+4,y,50,96,12,17,{pus:p})});
 k('balbal_4',(t,x,y,p)=>{const H=new Hacim(330,200,150,150,0),bb=B.balbal(.90,{s:11,eg:0});// yana devrilmiş, yarısı külde
  const b=ns(bb,p),a=1.12,c=Math.cos(a),s=Math.sin(a);for(let j=-150;j<20;j++)for(let i=-60;i<230;i++){const X=Math.round(b.ox+i*c+(-j-10)*-s),Y=Math.round(b.oy-(i*s+(-j-10)*c));if(X<0||Y<0||X>=b.w||Y>=b.h)continue;const q=(Y*b.w+X)*4;if(b.d[q+3])t.koy(x-70+i,y+j+4,[b.d[q],b.d[q+1],b.d[q+2]])}kes(t,y);birik(t,x+6,y,90,120,20,23,{pus:p})})},
oba(){// süs eşya: obada yaşayanlardan kalan. Hepsi puslu; basılan ve kırılan şeylerle karışmasın
 const k=(ad,W,Hh,ax,ay,f,pus=.40)=>{const t=new Tuval(W,Hh);f(t,ax,ay,pus);console.log(ad,teslim(t,ad,ax,ay))},ns=(H,p,ek={})=>altKes(nes(H,{pus:p,rim:1,rimEsik:4,...ek}),1),ag=(q,i)=>(u,v)=>(noise(u*6+i*7,v*3,i+q)-.5)*.5;
 k('kasa',420,260,200,210,(t,x,y,p)=>{// kağnının kırık kasası: burnu yere saplanmış, tahtası eksik
  const H=new Hacim(420,260,200,210,.10),e=-.19,c=Math.cos(e),q=Math.sin(e),A=(u,v,z)=>[-112+u*c-v*q,44+u*q+v*c,z];for(const z of[-46,46])H.boru(A(-14,0,z),A(248,0,z),8,7,M.AHSAP,{s:z+60,doku:agac(3)});for(const u of[20,96,168,224])H.boru(A(u,-6,-52),A(u,-6,52),5,5,M.AHSAP,{s:u});
  for(let i=0;i<6;i++){if(i==3)continue;const z=-40+i*16,L=i==1?70:i==4?88:116,o=A(L-4,7,z);H.kutu(o,[L*c,L*q,0],[-3.4*q,3.4*c,0],[0,0,7],M.AHSAP,{al:ag(3,i)})}
  for(const z of[-50,50])for(const[u,h]of z>0?[[0,52],[74,30],[222,46]]:[[0,52],[74,54],[150,50],[222,48]])H.boru(A(u,2,z),A(u-3,h,z*1.08),4.6,3.8,M.AHSAP,{s:u+z+300,kirik:h==30?10:0});H.boru(A(-8,50,-54),A(232,46,-54),4.4,3.8,M.AHSAP,{s:9});H.boru(A(-8,50,54),A(62,48,54),4.4,3.6,M.AHSAP,{s:10,kirik:12});
  kayaTop(H,[-84,15,10],26,17,20,5);t.res(ns(H,p),x,y);birik(t,x+72,y+1,60,60,13,5,{pus:p});birik(t,x-86,y+1,40,56,9,6,{pus:p})});
 k('kazan',240,170,110,130,(t,x,y,p)=>{const m={...I.MZL,[M.DEMIR]:mlz(['#3b2d2b','#57433b','#72594a'],['#8d705a','#ab8c6c','#cfae84'],'#f2d6a4')};t.res(ns(B.kazan(1.0),p,{mlz:p?I.puslaM(m,PL.pus,p):m}),x,y);birik(t,x-6,y+1,52,70,9,8,{pus:p})},.16);
 k('agil',560,230,60,190,(t,x,y,p)=>{t.res(ns(B.cit(1.12,{s:4,n:4}),p),x,y);birik(t,x+44,y+1,70,120,10,9,{pus:p});birik(t,x+236,y+1,40,60,8,12,{pus:p})});
 k('odun',340,240,150,200,(t,x,y,p)=>{// iskele ve direk bu tomruklardan kuruldu
  const H=new Hacim(340,240,150,200,.04),r=rng(8);let n=0;for(const[y0,xs]of[[17,[-76,-40,-3,34,71]],[47,[-58,-21,17,54]],[77,[-39,-1,37]]])for(const x0 of xs){n++;if(n==10)continue;const R_=r(15.5,19),X=x0+r(-1.5,1.5),Y=y0+r(-1,1),zz=r(-6,8),ox=r(-4,4),oy=r(-3,3),s_=n;H.kabart((a,b)=>{const d=Math.hypot(a-X,b-Y)/R_*(1+(noise(Math.atan2(b-Y,a-X)*2+4,s_,3)-.5)*.10);if(d>1)return null;if(d>.84)return[zz-2-(d-.84)*26,M.AHSAP,-.42+(hash(a>>1,b>>1,s_)-.5)*.2];const h=Math.hypot(a-X-ox*(1-d),b-Y-oy*(1-d));const cat=Math.abs(Math.atan2(b-Y-oy,a-X-ox)-(s_*1.7%6.28-3.14))*h<1.1&&d>.15;return[zz+(d<.12?-.6:0),M.AHSAP,.20+(Math.sin(h*1.5+noise(a/7,b/7,s_)*1.6)>.45?-.24:0)+(cat?-.5:0)+(noise(a/9,b/9,s_+3)-.5)*.2]},X-R_-1,Y-R_-1,X+R_+1,Y+R_+1)}H.boru([-98,0,26],[-90,70,26],5.5,4.6,M.AHSAP,{s:31});H.boru([98,0,26],[93,64,26],5.5,4.6,M.AHSAP,{s:32});
  const b=ns(H,p);t.res(b,x,y);birik(t,x,y+1,90,120,11,13,{pus:p})});
 k('tug',90,170,16,18,(t,x,y)=>{// obanın tuğu: at kuyruğu, gözcü direğinin kolunda asılı. Rüzgârda sallanır (canli.py)
  const KU=['#4a3632','#6a4e42','#8b6a54','#ab8a68','#d4b482'].map(R),r=rng(6);for(let i=0;i<54;i++){const x0=r(-6,6),L=r(44,74),eg=r(5,18),dl=r(-3,3);for(let j=0;j<L;j++){const u=j/L,X=x+x0*(1+u*1.1*(1-u*.5))+eg*u*u+Math.sin(u*5+i)*1.2*u+dl*u,Y=y+12+j*.97;const v=kis(.30+(x0+6)/12*.40+(noise(i*3,j/14,3)-.5)*.6+(u>.9?.2:0));t.koy(Math.round(X),Math.round(Y),KU[kis(v*5|0,0,4)])}}
  for(let j=0;j<16;j++)for(let i=-8;i<=8;i++){const v=1-Math.abs(i/8.5),q=j%4<1?-.25:0;if(i*i/70+((j-8)*(j-8))/70<1.05)t.koy(x+i,y+j,R(PL.ahsap?'#b08a5c':'#b08a5c').map(c=>c*(.55+.5*v+q)))}});
},
kirilan(){
 // teker arabasından kopmuş: kırık dingil göbeğinden çıkar, önünde boyunduruk yatar (kasa ayrı süs parçası)
 {const Y2=new Hacim(300,300,150,262,.1);Y2.boru([-6,50,-34],[-112,22,-20],8.5,7,M.AHSAP,{s:4,kirik:12,doku:agac(4)});halat(Y2,-52,40,-14,8,3,1.4);
  const TK=new Hacim(300,300,150,262,.1),on=tekerF();TK.kabart((x,y)=>{if(y<-6)return null;const q=on(x,y);if(q)return[q[0],M.AHSAP,q[1]];const a=on(x-8,y+1);if(a)return[-15,M.AHSAP,-.34];return null},-80,-6,86,130);
  const yk=kulle(nes(Y2,{rimEsik:6}),5,7),b=altKes(nes(TK,{rimEsik:6}),2),x=b.ox,y=b.oy;yar(b,[[x+46,y-128],[x+36,y-104],[x+27,y-88],[x+16,y-71]],'x',[4,2],[2,1],5);kil(b,[[x-66,y-34],[x-46,y-42],[x-24,y-47]],6);kulle(b,4,11);
  const BY=new Hacim(300,300,150,262,.1);BY.boru([34,9,40],[134,15,40],6.5,5.5,M.AHSAP,{s:9,doku:agac(2)});for(const[x,k]of[[58,1],[108,0]]){BY.boru([x-9,12,42],[x-12,k?46:40,44],3,2.4,M.AHSAP,{s:x});BY.boru([x+9,12,42],[x+13,k?44:20,44],3,2.4,M.AHSAP,{s:x+1,kirik:k?0:6});if(k)BY.boru([x-12,45,44],[x+13,43,44],2.2,2.2,M.IP)}
  const by_=altKes(nes(BY,{rimEsik:4}),1),t=new Tuval(300,300);t.res(yk,150,262);t.res(b,150,262);t.res(by_,150,264);birik(t,146,264,62,96,14,3);parca(t,156,266,8,6,74,PL.ahsap,M.AHSAP);console.log('kagni_tekeri',teslim(t,'kagni_tekeri',150,262))}
 kirik('catlak_tas_1',[[-26,26,0,44,36,30,3],[36,17,8,36,25,26,8]],[[[[-22,70],[-32,46],[-18,24],[-26,-4]],'x',[10,3],[3,0]],[[[36,48],[30,24],[38,-4]],'x',[6,2],[1,0]]],2,[[[-18,26],[0,18]],[[-32,46],[-52,34]]]);
 kirik('catlak_tas_2',[[-14,17,0,34,25,24,5],[28,10,6,21,16,16,9]],[[[[-16,46],[-23,24],[-12,-4]],'x',[8,2],[2,0]]],5,[[[-21,24],[-5,16]]],[200,130,90,100],.8);
 kirik('catlak_tas_3',[[2,40,0,27,50,26,12],[-26,11,6,17,15,16,4],[27,8,8,13,11,13,6]],[[[[12,96],[2,70],[10,44],[-2,18],[4,-4]],'x',[8,3],[3,0]]],7,[[[2,70],[-16,60]],[[10,44],[24,34]]],[200,190,100,150],.8)},
ayak(){
 // kaya sütun: üstündeki basamağın kayası aşağı devam eder; yatay ayrılmalarla dilimlenmiş, dibi döküntülü. Uzaklaştıkça değil, aşağı indikçe pusa karışır
 {const W=330,H0=560,cx=W/2,H=new Hacim(W,H0,cx,H0-1,0),KT=[0,70,118,196,250,330,372,452,512,600],r=rng(19),of=KT.map(()=>[r(-9,9),r(-9,9),r(.84,1.12),r(-.10,.10)]);
  const en=y=>58+46*Math.pow(1-kis(y/170),1.9)+34*Math.pow(kis((y-330)/200),1.7);
  H.kabart((x,y)=>{let k=0;const yy=y+(noise(x/42,3,5)-.5)*16+x*.05;while(k<KT.length-2&&yy>=KT[k+1])k++;const[o1,o2,oe,eg]=of[k],a=yy-KT[k],b=KT[k+1]-yy,X=x-o1+(y-KT[k])*eg,E=en(y)*oe+(noise(y/11,x<0?4:7,3)-.5)*13+(noise(y/4,x<0?14:17,3)-.5)*4-(a<9?(9-a)*.9:0)-(b<7?(7-b)*.7:0),u=X/E;if(Math.abs(u)>1)return null;const q=K.kaya(x+k*211+500,1700-y,0),kn=(1-Math.abs(u))*E;return[q[0]*.55+Math.min(1,kn/16)*17+(k%2?3:0)-(a<3?(3-a)*3.5:0),M.TAS,q[2]*.8-(a<3?.34:0)+(b<5?.10:0)-(u>.62?.12:0)]},-cx,0,cx,H0-1);
  for(const[x,y,a,b,s]of[[-104,16,34,26,31],[96,14,40,24,32],[-62,12,30,20,33],[54,10,26,17,34],[134,8,20,13,35],[-140,7,18,12,36]])kayaTop(H,[x,y,26],a,b,20,s);
  const b=nes(H,{rimEsik:9,rimAz:.45});const ps=R(PL.pus);for(let j=0;j<H0;j++){const a=.03+.25*sm(kis((j-60)/360));for(let i=0;i<W;i++){const q=(j*W+i)*4;if(b.d[q+3])for(let e=0;e<3;e++)b.d[q+e]+=(ps[e]-b.d[q+e])*a}}
  const t=new Tuval(W,H0);t.res(b,cx,H0-1);t.yaz('ayak_kaya.png');console.log('ayak_kaya',W,H0,'eksen',cx)}
 // gözcü direği: iki yandan payandalı tek direk
 {const W=190,H0=480,H=new Hacim(W,H0,95,H0-1,.04);H.boru([-3,-6,0],[2,H0+6,0],14,12,M.AHSAP,{s:1,doku:agac(1)});for(const k of[-1,1]){H.boru([k*48,H0-10,6],[k*5,H0-104,8],7,6.5,M.AHSAP,{s:k+4,doku:agac(3)})}H.boru([-28,0,12],[-6,96,8],7,5.5,M.AHSAP,{s:8,doku:agac(5)});H.boru([40,0,10],[8,74,8],6.5,5.5,M.AHSAP,{s:9,doku:agac(6)});
  halat(H,1,H0-100,17,15,6);halat(H,0,H0-150,15,14,4);halat(H,-3,88,16,16,5);sarkan(H,13,H0-160,16,48,1);for(const y of[190,232,274])H.boru([-24,y,14],[24,y+3,14],4,3.6,M.AHSAP,{s:y});for(const y of[190,232,274])halat(H,0,y+1,18,6,2,2.4,2);
  H.boru([-4,H0-78,12],[-70,H0-68,12],5,4,M.AHSAP,{s:44,doku:agac(4)});H.boru([-10,H0-108,10],[-48,H0-74,10],3.6,3.2,M.AHSAP,{s:45});
  const b=nes(H,{rimEsik:6,pus:.10});const t=new Tuval(W,H0);t.res(b,95,H0-1);t.yaz('ayak_direk.png');console.log('ayak_direk eksen 95')}
 // üst adayı kaya sütuna bağlayan payanda: adanın altında kiriş, sütundan çıkan iki destek; sağdaki iskeleyle aynı yapım
 {const W=300,H0=330,H=new Hacim(W,H0,0,H0-1,.04),Yy=y=>H0-1-y;H.boru([4,Yy(16),6],[246,Yy(12),6],11,11.5,M.AHSAP,{s:12,bas:1,doku:agac(12)});H.boru([232,Yy(270),0],[52,Yy(22),0],9.5,8.5,M.AHSAP,{s:13,doku:agac(13)});H.boru([204,Yy(200),-4],[122,Yy(22),-4],6.5,6,M.AHSAP,{s:14,doku:agac(14)});for(const[x,y]of[[56,22],[124,22]])for(let j=-2;j<=2;j++)H.boru([x+j*4.2-2,Yy(y+10),18],[x+j*4.2+2,Yy(y-18),18],2.2,2.2,M.IP,{s:j+9,doku:t=>((t/3.1)%1<.35?-.42:.12)});sarkan(H,98,Yy(26),16,40,3);
  const b=nes(H,{rimEsik:6});const t=new Tuval(W,H0);t.res(b,0,H0-1);t.yaz('ayak_payanda.png');console.log('ayak_payanda')}
 // duvara saplanmış iskele: kiriş, dikme, iki payanda
 {const W=640,H0=250,H=new Hacim(W,H0,0,H0-1,.04),Yy=y=>H0-1-y;H.boru([6,Yy(26),0],[W+20,Yy(20),0],13.5,14.5,M.AHSAP,{s:9,bas:1,doku:agac(9)});H.boru([418,Yy(34),-6],[424,-10,-6],12,13,M.AHSAP,{s:6,doku:agac(6)});H.boru([292,Yy(38),8],[414,Yy(158),8],7.5,7,M.AHSAP,{s:7,doku:agac(7)});H.boru([428,Yy(170),8],[W-14,Yy(40),8],7.5,7,M.AHSAP,{s:8,doku:agac(8)});H.boru([210,Yy(44),-18],[W,Yy(38),-18],8,8,M.AHSAP,{s:10});
  for(const x of[288,420,W-26])for(let j=-2;j<=2;j++)H.boru([x+j*4.3-2,Yy(42),16],[x+j*4.3+2,Yy(6),16],2.3,2.3,M.IP,{s:j+9,doku:t=>((t/3.1)%1<.35?-.42:.12)});halat(H,418,Yy(166),16,14,5);sarkan(H,110,Yy(38),14,44,2);sarkan(H,300,Yy(44),16,30,4);
  const b=nes(H,{rimEsik:6});const t=new Tuval(W,H0);t.res(b,0,H0-1);t.yaz('ayak_iskele.png');console.log('ayak_iskele')}
 for(const[n,s]of[[2,4],[3,7]]){const[t,ax,ay]=sahanlik(n,s);console.log('sahanlik_'+n,teslim(t,'sahanlik_'+n,ax,ay))}},
cadir(){// çökmüş keçe çadır ve yanmış iskelet. Nakışın alı solmuş: al yalnız çırağın ve sıçrama taşının
 const soluk=mlz(['#4d3630','#6d4a3e','#8a6250'],['#9a705a','#b98d70','#d8b08c'],'#f0cda2');const mz=p=>({mlz:p?I.puslaM({...I.MZL,[M.SUS]:soluk},PL.pus,p):{...I.MZL,[M.SUS]:soluk},rimEsik:6});
 for(const[ad,H,sol,sag,p]of[['yikik_cadir',B.cadir(.92),190,250,.13],['cadir_iskelet',B.cadir(.80,{tur:'iskelet',s:5}),180,230,.20]]){const b=nes(H,mz(p));const t=new Tuval(860,460),x=420,y=410;t.res(altKes(b,2),x,y);birik(t,x-10,y+1,sol,sag,13,ad.length,{pus:p});console.log(ad,teslim(t,ad,x,y))}},
koz(){// yanık yerde hâlâ yanan köz: kömür kütükler, aralarında sıcak noktalar; ışığı ayrı resim, oyunda ağır ağır nefes alır
 const r=rng(5),W=230,Hh=60,t=new Tuval(W,Hh),x=110,y=46,H=new Hacim(W,Hh,x,y,.12);for(let i=0;i<9;i++){const a=r(-78,70),L=r(18,44),e=r(-.25,.35);H.boru([a,r(2,6),r(-6,10)],[a+L*Math.cos(e),r(3,8)+L*Math.sin(e)*.5,r(-6,12)],r(3,5),r(2.4,4),M.IS,{s:i,kirik:5})}
 const b=altKes(nes(H,{rim:1,rimEsik:4}),1);birik(t,x-6,y,88,100,7,6);t.res(b,x,y);const kz=PL.koz.map(R),N=[];for(let k=0;k<90;k++){const X=x+r(-74,84)|0,Y=y-r(-1,13)|0;if(!t.d[(Y*W+X)*4+3])continue;const n=1+r(0,4)|0;for(let i=-n;i<=n;i++)for(let j=0;j<2;j++)if(hash(X+i,Y+j,k)<.72&&t.d[((Y+j)*W+X+i)*4+3])t.koy(X+i,Y+j,kz[Math.abs(i)>n-1?0:Math.abs(i)==0&&n>1?3:hash(i,k)<.5?2:1]);N.push([X,Y])}
 console.log('koz',teslim(t,'koz',x,y));const s=new Tuval(300,150);for(let j=0;j<150;j++)for(let i=0;i<300;i++){const d=Math.hypot((i-150)/128,(j-100)/(j<100?84:34));if(d<1)s.orts(i,j,R('#ff7a30'),.95*(1-d)**1.9,20)}console.log('koz_isik',teslim(s,'koz_isik',150,100,[0,0,300,150]))},
ot(){// boyları karışık, kökü kabuğun içinde; ucu altın, dibi koyu
 const k=(ad,L,en)=>{const t=new Tuval(320,170);for(const[dx,h,n,s,kl,yan]of L)D.tutam(t,150+dx,146+(s%3),h,.42,yan?PL.otYanik:PL.ot,s,{n,rim:yan?null:PL.otUc,kal:kl||2.4,en:en||.6,az:.30});console.log(ad,teslim(t,ad,150,142))};
 k('ot_2',[[-26,14,7,21],[-12,27,11,22],[2,44,9,23,2],[11,22,12,24],[26,12,7,25]],.55);k('ot_3',[[-44,11,7,31],[-30,24,10,32],[-14,40,13,33],[0,30,12,34],[13,56,9,35,2.2],[24,26,12,36],[42,14,8,37]],.55);k('ot_4',[[-8,62,11,41,2.6],[4,84,9,42,2.6],[14,48,11,43],[26,20,8,44]],.40);
 k('ot_5',[[-80,10,8,51],[-64,17,9,52],[-40,30,12,53],[-22,18,10,54],[-4,24,12,55],[14,38,11,56],[34,22,12,57],[58,14,9,58],[80,9,7,59]],.6);k('ot_6',[[-24,12,7,61,2,1],[-8,24,9,62,2.2,1],[8,17,9,63,2,1],[22,10,6,64,2,1]],.5);k('ot_7',[[-6,30,5,71,2],[6,18,5,72,2]],.4)},
kul(){for(const[ad,sol,sag,h,s]of[['kul_yigini_1',46,112,20,21],['kul_yigini_2',26,64,9,33]]){const t=new Tuval(260,80);birik(t,90,60,sol,sag,h,s);console.log(ad,teslim(t,ad,90,60))}},
iz(){// toprağa gerçekten gömülü kalıntılar: aynı dünya yerindeki kayanın içinde oyuk açılır, kemik içinde kalır, üstüne toprak biner. Yer: dünya pikseli (karo 2048x1024)
 const yama=(ad,X0,Y0,W,Hh,f)=>{const t=K.levha(X0,Y0,W,Hh,(x,y)=>{const q=K.nokta(x,y),e=f(x-X0,y-Y0,q);return e||q},{}),o=(x,y)=>kis(Math.min(x,y,W-1-x,Hh-1-y)/18-.1+(noise(x/14,y/12,3)-.5)*.9);K.erit(t,o);t.yaz(ad+'.png');console.log(ad,X0,Y0,W,Hh)};
 module.exports.yama=yama;
 const YER=JSON.parse(require('fs').readFileSync(__dirname+'/iz_yer.json'));
 for(const[ad,tur,X0,Y0]of YER){if(tur=='kaburga')yama(ad,X0,Y0,300,190,(x,y,q)=>{const cu=Math.hypot((x-150)/138,(y-92)/74)+(noise(x/26,y/20,8)-.5)*.42;if(cu>1.06)return null;const dip=q[0]-16*sm(kis((1.06-cu)*3.2));let z=-1e9,a=0;// omurga
   const oy=54+16*Math.sin(x/90+.4),om=Math.abs(y-oy);if(x>30&&x<262&&om<9.5&&mod(x+y*.3,22)>3){z=q[0]-6+Math.sqrt(1-(om/9.5)**2)*8;a=.05}
   for(let i=0;i<8;i++){const x0=48+i*27,L=(i==5?38:92-Math.abs(i-3)*9),u=(y-oy-4)/L;if(u<0||u>1)continue;const cx=x0+26*Math.sin(u*2.5)-u*10,w=5.4*(1-u*.42),e=Math.abs(x-cx)/w;if(e<1){const v=q[0]-9+Math.sqrt(1-e*e)*7-u*4;if(v>z){z=v;a=.02-u*.12}}}
   const ort=noise(x/30,y/24,19)>.60||cu>.98;if(z>dip&&!ort)return[z,M.DERI,a-.12];return[dip,M.TOPRAK,-.16-(cu>.90?.12:0)+(noise(x/8,y/6,5)-.5)*.3]});
  if(tur=='kok'){const r=rng(X0+7),S=[];const dal=(x,y,a,L,k)=>{for(let i=0;i<L;i+=2){const w=k*(1-i/L*.8);S.push([x,y,w]);a=kis(a+(noise(i/16,k*40+x,6)-.5)*.42,-1.3,1.3);x+=Math.sin(a)*2;y+=Math.cos(a)*2;if(k>1.6&&i%44===30)dal(x,y,a+(r()<.5?-.8:.8),L*.48*r(.7,1.1),k*.55)}};dal(70,-4,.15,210,6);dal(112,-4,.45,130,4);dal(44,-4,-.35,110,3.4);
   yama(ad,X0,Y0,210,230,(x,y,q)=>{let z=null,d0=9;for(const[a,b,w]of S){const d=Math.hypot(x-a,y-b);if(d<w){const v=q[0]+Math.sqrt(w*w-d*d)*1.3-1.5;if(z===null||v>z)z=v}else d0=Math.min(d0,d-w)}if(z!==null)return[z,M.AHSAP,-.10+(noise(x/3,y/16,3)-.5)*.4];if(d0<4)return[q[0]-4+d0,q[1],q[2]-.22];return null})}}}};
module.exports={sahanlik,yar,kil,parca,kayaTop,tekerF,halat,sarkan,agac};
if(require.main===module)for(const k of process.argv.slice(2).length?process.argv.slice(2):Object.keys(is)){const z=Date.now();is[k]();console.log('  '+k,Date.now()-z,'ms')}
