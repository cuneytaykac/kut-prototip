// node esya.js : sıçrama taşı, süs heykeller, kırılan eşya, basamak ayakları, ot, kül. Üç dil:
// basılan = petrol, üstü beyaz kabuk · sıçranan = boynuzlu dikili taş + mavi bez + kor işaret · kırılan = koyu gövde, çatlağından ışık sızar
const O=require('./ortak.js'),{noise,fbm,rng,kis,sm,karis,R,by,mlz,boya,Hacim,MZ:M,Tuval,hash,icinde,puslaM}=O,PL=require('./palet.js'),B=require('./oba.js'),D=O.D,Y=require('./yer.js');
const mt=q=>mlz(q.g,q.i,q.k,q.c),TAS={[M.TAS]:mt(PL.tas),[M.KUL]:mt(PL.kabuk),[M.TOPRAK]:mt(PL.toprak),[M.IS]:mlz(['#163f4b','#215560'],['#2f6d76','#4b8c8c'],'#8fbda9'),[M.SUS]:mlz(['#152879','#1c3c9e','#2350c4'],['#2d66de','#5a96f4','#a8cffd'],'#dcedff','#0b1136'),[M.AHSAP]:mlz(['#1c3f49','#2d5a60','#456f6f'],['#5d8a80','#8bab8e','#c2cfa4'],'#f1efca','#123039'),[M.IP]:mlz(['#2c4a4a','#54685a'],['#8a8f66','#b9b27c'],'#e0d69c')};
const L=PL.ISIK,nes=(H,m=TAS,ek={})=>boya(H,{L,mlz:m,rim:2,rimEsik:6,yuz:1,gur:.3,dg:.55,ort:.40,golge:90,dolgu:[-.45,.5,.55],isik:.92,...ek});
const altKes=(b,pay=2)=>{for(let j=Math.max(0,b.oy+pay|0);j<b.h;j++)for(let i=0;i<b.w;i++)b.d[(j*b.w+i)*4+3]=0;return b};
const kulDip=(t,x,y,w,h,s,m=['#868c8f','#9c9f9e','#b0b0aa'])=>{const c=m.map(R),g=R('#5a636b'),u=R('#c3c2b8');for(let i=-w;i<w;i++){const q=i/w,hh=h*Math.pow(1-q*q,1.2)*(.55+.7*noise((x+i)/30,s,4))+1;for(let j=-Math.round(4*(1-q*q));j<hh;j++){const d=hh-j,v=.9-d/h*.7-q*.25+(by(x+i,y-j)-.5)*.2;t.koy(x+i,y-j,d<1.4?u:v>.62?c[2]:v>.36?c[1]:v>.12?c[0]:g)}}};
const g=(d,w)=>Math.exp(-(d*d)/(w*w));
// ---- sıçrama taşı: geyik boynuzlu dikili taş. Boynuzlar yukarı açılır (yukarı atıl); belinde mavi bez
function sicrama(){const H=new Hacim(160,280,72,256,0);
 const eg=x=>x*.04,V=152;// V: omuz çizgisi; üstü yüz
 H.kabart((px,py)=>{const y=py,x=px-eg(y);if(y<-6||y>V+46)return null;const ust=y>V+26?Math.sqrt(Math.max(0,1-((y-V-26)/20)**2)):1;const w=(y<V?31+7*kis(1-y/70)+4*g(y-134,16):25+2*g(y-V-14,16))*(y>V+26?.35+.65*ust:1)+(noise(y/15,2,5)-.5)*3.2;const u=Math.abs(x)/w;if(u>1)return null;let z=15*Math.sqrt(1-u**3.2),a=(fbm(x/24,y/34,3,2)-.5)*.30;
  if(y>=V-2){const q=y-V+104;z+=4.5*g(q-(130-.012*x*x),3.2)*kis((21-Math.abs(x))/5)+7*kis((4.8-Math.abs(x)*(1.2-(130-q)*.02))/2)*kis((131-q)/3)*kis((q-112)/2);const ex=Math.abs(x)-10;z-=5*g(ex,5.4)*g(q-123,4.2);z+=2.4*g(q-109.5+(Math.abs(x)>3?(Math.abs(x)-3)*.24:0),1.9)*kis((13-Math.abs(x))/4);z+=2}
  else{// işaretin yuvası: göğüste sığ, yuvarlak oyuk; çevresinde tek halka
   const d=Math.hypot(x-9,y-118);if(Math.abs(d-24)<1.6){z-=3;a-=.32}
   if(y<80&&y>74||y<44&&y>39){z-=2.6;a-=.2}const ct=Math.abs(fbm(x/46+3,y/40,9,2)-.5);if(ct<.008){z-=3;a-=.3}}
  return[z,M.TAS,a]},-60,-8,64,V+50);
 for(const s of[-1,1]){const P=[[11,V+38],[23,V+50],[31,V+63],[34,V+78],[30,V+93]],q=t=>{const i=Math.min(P.length-2,t|0),f=t-i;return[(P[i][0]+(P[i+1][0]-P[i][0])*f)*s+7.5,P[i][1]+(P[i+1][1]-P[i][1])*f,4]};let p=null;for(let i=0;i<=16;i++){const c=q(i/16*4),r=7.6-i*.32;if(p)H.boru(p,c,r+.3,r,M.TAS,{s:3});p=c}
  for(const[t,dx,dy,r]of[[1.1,-9,15,4.4],[2.0,13,9,4.2],[2.9,-10,12,3.6]]){const a=q(t);H.boru(a,[a[0]+dx*s,a[1]+dy,6],r,1.9,M.TAS,{s:5})}}
 // mavi bez: bele iki kez dolanır, uçları sağa uçar
 for(const[yy,k]of[[66,1],[57,2]])H.yuzey((u,v)=>{const a=(u-.5)*3.0,x=Math.sin(a)*(38+k),y=yy-v*11+Math.sin(u*7+k)*1.6-Math.cos(a)*3+3;return[x+eg(y),y,Math.cos(a)*21+3+k+Math.sin(v*9)*1.2]},40,8,M.SUS,{al:(u,v)=>(noise(u*12,v*6,3+k)-.5)*.4});
 H.boru([25,58,25],[35,54,25],7,6.5,M.SUS,{s:2});
 for(const[L0,g0,dy,f]of[[58,14,2,0],[46,12,-18,1.4]])H.yuzey((u,v)=>[33+u*L0,58-v*g0*(1-.3*u)+dy*u+Math.sin(u*5.5+f+v*.6)*6*(.25+u),22+Math.cos(u*6+f)*7],24,5,M.SUS,{sil:(u,v)=>u>.86&&Math.abs(v-.5)<(u-.86)*3,al:(u,v)=>Math.sin(u*5.5+f+v)*.25});
 const t=new Tuval(180,280);t.res(altKes(kulle(nes(H),4,6),2),72,256);kulDip(t,72,256,50,10,4);return t}
const yaz=(t,ad,fx,fy,W,Hh,ax,ay)=>{// ayak noktasını oyundaki sayıya oturtur: (fx,fy) -> (ax,ay), W x Hh resimde
 const o=new Tuval(W,Hh);for(let j=0;j<Hh;j++)for(let i=0;i<W;i++){const x=i-ax+fx,y=j-ay+fy;if(x<0||y<0||x>=t.w||y>=t.h)continue;const s=(y*t.w+x)*4,q=(j*W+i)*4;for(let k=0;k<4;k++)o.d[q+k]=t.d[s+k]}o.yaz(ad+'.png');const k=t.kutu();const disi=[k[0]<fx-ax,k[1]<fy-ay,k[2]>fx-ax+W,k[3]>fy-ay+Hh];if(disi.some(Boolean))console.log('TAŞTI',ad,k,[fx-ax,fy-ay,fx-ax+W,fy-ay+Hh])};
// ---- yarık: parça, kırık bir çizgi boyunca gerçekten kayar. Arası koyu ve derin; ışığa bakan kenarı açık, içinde en çok ince, sönük bir kor çizgisi
// P: çizginin köşeleri. yon 'x': çizginin sağı kayar, 'y': üstü kayar. a0->a1: açıklık çizginin başından sonuna nasıl değişir (piksel)
const YK=R('#060c11'),YI=R('#0f1c23'),KOR=R('#a8562c'),ACIK=R('#c4cfae');
function yar(b,P,yon,[dx0,dy0],[dx1,dy1],s=1,kor=[.25,.62],enAz=4){const r=rng(s*31+7),w=b.w,h=b.h,n=new Uint8ClampedArray(b.d.length),u=yon=='x'?h:w,c=new Float32Array(u).fill(NaN),k=yon=='x'?[1,0]:[0,1];
 P=P.slice().sort((p,q)=>p[k[0]]-q[k[0]]);const Q=[];for(let i=0;i<P.length-1;i++){const A=P[i],B=P[i+1],m=Math.max(1,Math.round((B[k[0]]-A[k[0]])/r(6,10)));for(let j=0;j<m;j++)Q.push([A[k[0]]+(B[k[0]]-A[k[0]])*j/m,A[k[1]]+(B[k[1]]-A[k[1]])*j/m+(j?r(-3.6,3.6):0)])}Q.push([P[P.length-1][k[0]],P[P.length-1][k[1]]]);
 let j=0;const q0=Q[0][0],q1=Q[Q.length-1][0];for(let v=Math.ceil(q0);v<=q1&&v<u;v++){while(j<Q.length-2&&v>Q[j+1][0])j++;const f=(v-Q[j][0])/Math.max(.01,Q[j+1][0]-Q[j][0]);if(v>=0)c[v]=Q[j][1]+(Q[j+1][1]-Q[j][1])*f+(hash(v>>1,s,3)-.5)*1.6}
 const kay=v=>{const t=kis((v-q0)/(q1-q0));return[Math.round(dx0+(dx1-dx0)*t),Math.round(dy0+(dy1-dy0)*t)]},ic=(x,y)=>{const v=yon=='x'?y:x,o=yon=='x'?x:y;if(v<q0||v>q1||isNaN(c[v]))return yon=='x'?false:false;return yon=='x'?o>c[v]:o<c[v]};
 const cp=(i,o)=>{for(let e=0;e<4;e++)n[o+e]=b.d[i+e]},M_=new Uint8Array(w*h);// 1 sabit, 2 kayan
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=(y*w+x)*4;if(b.d[i+3]&&!ic(x,y)){cp(i,i);M_[y*w+x]=1}}
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const v=yon=='x'?y:x;const[dx,dy]=kay(v),X=x-dx,Y=y-dy;if(X<0||Y<0||X>=w||Y>=h||!ic(X,Y))continue;const i=(Y*w+X)*4;if(b.d[i+3]){cp(i,(y*w+x)*4);M_[y*w+x]=2}}
 // aradaki boşluk: iki yanı dolu olan yer koyu dolar, silüetin ağzında çentik kalır
 for(let v=Math.max(0,Math.ceil(q0));v<=q1&&v<u;v++){if(isNaN(c[v]))continue;let e0=-1,e1=-1;const o=Math.round(c[v]),at=z=>yon=='x'?(v*w+z):(z*w+v),mx=yon=='x'?w:h;const[dx,dy]=kay(v),ac=yon=='x'?dx:-dy;let z=o+(yon=='x'?-1:2);if(yon=='x'){while(z<mx&&!M_[at(z)]&&z<o+ac+4)z++;}for(let g=-3;g<=Math.abs(ac)+3;g++){const Z=yon=='x'?o+g:o-g;if(Z<1||Z>=mx-1||M_[at(Z)])continue;const i=at(Z)*4;let don=0,arka=0;for(let q=1;q<=Math.abs(ac)+5;q++){if(Z-q>=0&&M_[at(Z-q)])don=1;if(Z+q<mx&&M_[at(Z+q)])arka=1}if(!don||!arka)continue;const yq=yon=='x'?v:Z,ust=b.d[(Math.max(0,yq-3)*w+(yon=='x'?Z:v))*4+3];if(!ust&&yon=='x')continue;for(let q=0;q<3;q++)n[i+q]=YK[q];n[i+3]=255;M_[at(Z)]=3}}
 // kenarlar: koyunun ışığa bakan karşı dudağı açık, üst dudağı koyu; ortada kopuk kor çizgisi
 for(let y=1;y<h-1;y++)for(let x=1;x<w-1;x++){const i=y*w+x;if(M_[i]==3){let gen=0,yer=0;const ad=yon=='x'?1:w;let A=0,B=0;while(A<9&&M_[i-ad*(A+1)]==3)A++;while(B<9&&M_[i+ad*(B+1)]==3)B++;gen=A+B+1;yer=A;const v=yon=='x'?y:x,tt=(v-q0)/(q1-q0);if(A==0||(A==1&&gen>5))for(let q=0;q<3;q++)n[i*4+q]=YI[q];
   if(gen>=enAz&&yer==(gen>>1)&&tt>kor[0]&&tt<kor[1]&&hash(v>>2,s,9)<.8)for(let q=0;q<3;q++)n[i*4+q]=KOR[q]}
  else if(M_[i]&&(M_[i-1]==3||M_[i-w]==3)&&hash(x>>1,y>>1,s)<.78){for(let q=0;q<3;q++)n[i*4+q]+=(ACIK[q]-n[i*4+q])*.72}
  else if(M_[i]&&(M_[i+1]==3||M_[i+w]==3))for(let q=0;q<3;q++)n[i*4+q]+=(YI[q]-n[i*4+q])*.55}
 b.d.set(n);return b}
// ince kılcal çatlak: yalnız koyu, tek piksel, yanında soluk ışık
function kil(b,P,s=1){const r=rng(s*13+3);for(let i=0;i<P.length-1;i++){const A=P[i],B=P[i+1],n=Math.max(2,Math.round(Math.hypot(B[0]-A[0],B[1]-A[1])/6));let p=A;for(let j=1;j<=n;j++){const q=[A[0]+(B[0]-A[0])*j/n+(j<n?r(-2.4,2.4):0),A[1]+(B[1]-A[1])*j/n+(j<n?r(-2.4,2.4):0)],m=Math.ceil(Math.hypot(q[0]-p[0],q[1]-p[1])*1.5);for(let e=0;e<=m;e++){const x=Math.round(p[0]+(q[0]-p[0])*e/m),y=Math.round(p[1]+(q[1]-p[1])*e/m);for(const[dx,dy,c,a]of[[0,0,YK,.9],[1,1,ACIK,.35]]){const o=((y+dy)*b.w+x+dx)*4;if(b.d[o+3])for(let g=0;g<3;g++)b.d[o+g]+=(c[g]-b.d[o+g])*a}}p=q}}return b}
// eşyanın üstüne inen ince kül: yalnız yukarı bakan kenarda, dik yerde tutunmaz
const KT=['#8d9396','#a3a6a4','#b8b8b0'].map(R);
function kulle(b,kal=4,s=3){const w=b.w,h=b.h,ust=new Int16Array(w).fill(-1);for(let x=0;x<w;x++)for(let y=0;y<h;y++)if(b.d[(y*w+x)*4+3]>200){ust[x]=y;break}
 const D0=b.d.slice();for(let x=2;x<w-2;x++)for(let y=1;y<h-1;y++){const i=(y*w+x)*4;if(!D0[i+3]||D0[i-w*4+3])continue;let e0=0,e1=0;for(let q=-4;q<=4;q++)if(D0[((y+q)*w+x-3)*4+3]&&!D0[((y+q-1)*w+x-3)*4+3]){e0=q;break}for(let q=-4;q<=4;q++)if(D0[((y+q)*w+x+3)*4+3]&&!D0[((y+q-1)*w+x+3)*4+3]){e1=q;break}const eg=Math.abs(e1-e0),k=kal*(1-eg/7)*(.35+1.1*noise(x/9,y/30+s,s));for(let j=0;j<k;j++){const o=((y+j)*w+x)*4;if(!D0[o+3])break;const c=j<1?KT[2]:j<k*.6?KT[1]:KT[0];if(j<k-1||by(x,y+j)<.6)for(let q=0;q<3;q++)b.d[o+q]=c[q]}}return b}
const KOY=mlz(['#0a1f29','#122e39','#1c404a','#29535a'],['#31606390'.slice(0,7),'#447672','#6b9685','#a5bf9c'],'#e8efc6','#06151c'),AH=mlz(['#0f2329','#1a3336','#294641','#3b584c'],['#446050','#5f7259','#8c9069','#c9c48f'],'#f8f0c4','#0b1d22'),KM={...TAS,[M.TAS]:KOY,[M.AHSAP]:AH};
// kırık taş: iri düzlemli koyu gövde
const parca=(t,x,y,r,n,en)=>{for(let k=0;k<n;k++){const px=x+r(-en,en),py=y+r(0,3),w=r(5,13),hh=w*r(.5,.8),e=r(-.3,.3),ko=r(.3,.6);for(let j=0;j<hh;j++)for(let i=-w/2;i<w/2;i++){const u=i/(w/2),v=j/hh;if(Math.abs(u+e*v)+v*.55>1)continue;const c=v>.72-u*.2?'#c9d3ae':u<ko-.6?'#5d8a80':u<ko?'#2f5f66':'#123039';t.koy(px+i,py-j,R(c))}}};
function kirik(ad,W,Hh,ax,ay,T,S,c,Kl=[]){const H=new Hacim(W+60,Hh+60,ax+30,ay+30,.1);for(const[x,y,z,a,b,cc,s]of T)B.tasTop(H,[x,y,z],a,b,cc,s,M.TAS);const b=altKes(nes(H,KM,{rimAz:-1}),3),N=P=>P.map(([x,y])=>[x+ax+30,ay+30-y]);for(const[P,yon,a,e,kr]of S)yar(b,N(P),yon,a,e,c+yon.length,kr);for(const P of Kl)kil(b,N(P),c);kulle(b,5,c);altKes(b,3);const t=new Tuval(W+60,Hh+60);t.res(b,ax+30,ay+30);
 // önüne düşmüş kırıklar
 const r=rng(c);kulDip(t,ax+30,ay+32,Math.min(W*.44,ax-4),5,c);parca(t,ax+30,ay+33,r,7,W*.42);yaz(t,ad,ax+30,ay+30,W,Hh,ax,ay)}
const is={
sicrama(){const t=sicrama();yaz(t,'balbal_1',72,256,170,262,68,248)},
heykel(){// süs: soluk, arkada; dört ayrı biçim
 const P=puslaM(TAS,'#cfdfba',.50),k=(ad,f,W=190,H=240,fx=90,fy=214)=>{const t=new Tuval(W,H);f(t,fx,fy);const q=t.kutu();t.kes(q[0],q[1],q[2]-q[0],q[3]-q[1]).yaz(ad+'.png');console.log(ad,'boy',q[2]-q[0],q[3]-q[1],'ayak',fx-q[0],fy-q[1])},c=['#a9b1a8','#b7bbb0','#c4c6b9'];
 k('balbal_2',(t,x,y)=>{t.res(altKes(nes(B.balbal(.86,{s:9,eg:-.12}),P,{rim:1})),x,y);kulDip(t,x+3,y,50,10,9,c)});
 k('balbal_3',(t,x,y)=>{t.res(altKes(nes(B.balbal(.92,{s:4,eg:.36}),P,{rim:1})),x-22,y+14);for(let j=y+2;j<240;j++)for(let i=0;i<190;i++)t.d[(j*190+i)*4+3]=0;kulDip(t,x,y,58,18,12,c)});
 k('balbal_4',(t,x,y)=>{const b=nes(B.balbal(.95,{s:6,eg:.05}),P,{rim:1});t.res(b,x,y+88);for(let j=y+2;j<240;j++)for(let i=0;i<190;i++)t.d[(j*190+i)*4+3]=0;kulDip(t,x,y,62,20,15,c)});
 k('balbal_5',(t,x,y)=>{const b=nes(B.balbal(.9,{s:11,eg:-.05}),P,{rim:1});for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++)if(b.oy-j>124+(i-b.ox)*.35+(noise(i/7,3,2)-.5)*9)b.d[(j*b.w+i)*4+3]=0;t.res(altKes(b),x,y);kulDip(t,x,y,52,11,17,c)})},
kirilan(){
 {const Y2=new Hacim(300,300,150,262,.1);// tekerin üstüne binmiş araba oku ve kaya: teker kırılınca iner
  Y2.boru([-86,100,-8],[118,132,-8],7,5.5,M.AHSAP,{s:4,kirik:7});B.tasTop(Y2,[-20,140,-2],38,30,26,7,M.TAS);B.tasTop(Y2,[24,135,0],19,15,15,9,M.TAS);for(const x of[-58,-52,-46])Y2.boru([x,100,4],[x+3,116,4],2.4,2.4,M.IP);
  // önden görünen kağnı tekeri: ispit halkası, dört tahta, iki yarımay oyuk, ortada çıkık göbek. Alt üçte biri külde
  const TK=new Hacim(300,300,150,262,.1),RY=71,CY=53,KA=.97,eg2=-.16,ce=Math.cos(eg2),se=Math.sin(eg2),EK=[.35,1.42,2.5,3.6,4.65,5.75];
  const oyuk=(u,v)=>{const q=Math.abs(u)-31;return Math.hypot(q*1.55,v*.72)<14.5&&Math.abs(u)>23};
  const on=(x,y)=>{const X=x/KA,Yy=y-CY,d=Math.hypot(X,Yy),kn=RY+(noise(Math.atan2(Yy,X)*4+9,2,5)-.5)*1.6;if(d>kn)return null;const u=X*ce+Yy*se,v=-X*se+Yy*ce;
   if(d<19){if(d<7.5)return[27-(d>6?3:0),.10+(Math.abs(d-4)<.8?-.35:0)];if(d<9.2)return[17,-.55];return[14+7*Math.sqrt(Math.max(0,1-((d-13.5)/6)**2)),.26]}
   if(d>57){let z=7+2.2*(1-((d-64)/7.5)**2),al=.20+(noise(Math.atan2(Yy,X)*9,d/5,7)-.5)*.16;if(d<58.6)return[3,-.5];const t=Math.atan2(Yy,X)+Math.PI;for(const e of EK)if(Math.abs(t-e)*d<1.5)return[2,-.5];for(const e of EK){const m=(e+.52)%6.283;if(Math.hypot((t-m)*d,d-64)<2.3)return[z+2.4,-.62]}return[z,al]}
   if(oyuk(u,v))return null;const ta=Math.floor((v+80)/26.5),ar=Math.abs(((v+80)%26.5)-0),kay=[0,.05,-.07,.03,-.03,.04][ta%6];if(ar<1.7)return[-3.5,-.6];
   return[(noise(ta*3+1,1,2)-.5)*1.6,-.10+kay+(noise(u/26,v/2.6,ta+4)-.5)*.34+(d>53?-.16:0)+(d<24?-.14:0)]};
  TK.kabart((x,y)=>{if(y<-6)return null;const q=on(x,y);if(q)return[q[0],M.AHSAP,q[1]];const a=on(x-8,y+1);if(a)return[-15,M.AHSAP,-.34];return null},-80,-6,86,130);
  const yk=kulle(nes(Y2,KM,{L:[-.5,.6,.45],rimAz:-1}),5,7),b=altKes(nes(TK,KM,{L:[-.5,.6,.45],rimAz:-1}),2),x=b.ox,y=b.oy;
  // çatlak iki yerde: sağ üstte ispitten göbeğe inen yarık (parça 3 piksel kaymış), solda kılcal
  yar(b,[[x+46,y-128],[x+36,y-104],[x+27,y-88],[x+16,y-71]],'x',[3,1],[2,1],5,[.12,.86],3);
  kil(b,[[x-66,y-34],[x-46,y-42],[x-24,y-47]],6);kulle(b,4,11);
  const t=new Tuval(300,300);t.res(yk,148,258);t.res(b,150,262);kulDip(t,142,264,74,13,3);parca(t,150,267,rng(8),9,84);t.kes(150-104,262-206,220,220).yaz('kagni_tekeri.png');console.log('kagni_tekeri ayak 104 206')}
 kirik('catlak_tas_1',155,75,77,64,[[-30,26,0,40,34,30,3],[36,19,8,33,26,26,8]],[[[[-24,66],[-34,44],[-22,24],[-30,-4]],'x',[8,3],[2,0],[.2,.55]],[[[34,48],[30,24],[38,-4]],'x',[6,2],[1,0],[2,3]]],2,[[[-22,26],[-4,18]],[[-34,44],[-52,34]]]);
 kirik('catlak_tas_2',109,51,58,40,[[-16,16,0,32,24,24,5],[26,11,6,20,16,16,9]],[[[[-18,44],[-24,24],[-14,-4]],'x',[7,2],[1,0],[2,3]]],5,[[[-22,24],[-6,16]]]);
 {// dikme: belinden çatlamış, sola eğik; tepesindeki kaya basamağın kenarından sarkar
  const Hn=new Hacim(230,260,120,215,.1),w=y=>19+5*Math.abs(y-58)/58;Hn.kabart((x,y)=>{if(y<-4||y>122)return null;const cx=-y*.20,u=(x-cx)/(w(y)+(noise(y/9,3,5)-.5)*6);if(Math.abs(u)>1)return null;const z=Y.kaya(x+300,900-y);return[z[0]*.28+15*Math.sqrt(1-u*u*.9),M.TAS,z[2]*.8+(u<-.5?.12:0)]},-60,-6,60,124);
  B.tasTop(Hn,[-36,150,4],52,34,34,12,M.TAS);B.tasTop(Hn,[26,16,8],16,13,14,4,M.TAS);const b=altKes(nes(Hn,KM,{rimAz:-1}),3),x=b.ox,y=b.oy;yar(b,[[x-60,y-74],[x-34,y-70],[x-14,y-54],[x+4,y-60],[x+30,y-46]],'y',[-7,-3],[-7,-9],4,[.42,.78]);kil(b,[[x-14,y-52],[x-20,y-20]],3);kil(b,[[x-22,y-86],[x-16,y-108]],5);kulle(b,6,5);altKes(b,3);const t=new Tuval(230,260);t.res(b,120,215);kulDip(t,118,217,40,6,8);parca(t,122,220,rng(5),8,44);t.kes(120-98,215-200,170,212).yaz('catlak_tas_3.png');console.log('catlak_tas_3 ayak 98 200')}},
ayak(){// basamağı tutan üç gövde: taşlaşmış ağaç, üst üste kaya (obo), eski gözcü kulesinin direkleri. Puslu: duvar sanılmaz
 const P=(q)=>puslaM({...TAS,[M.TAS]:mlz(['#12353f','#1c4a54','#2c6068'],['#47777a','#6f988a','#a3bb98'],'#dbe0b8','#0c2630'),[M.AHSAP]:mlz(['#1a2f33','#2f4646','#4a5f55'],['#6c7b62','#94966c','#c3b67e'],'#ecdca0','#10252b'),[M.IP]:mlz(['#5a5640','#7c7450'],['#a39662','#c8b878'],'#eadb9c')},'#a9c6ab',q);
 {const W=380,H0=500,cx=W/2,Hn=new Hacim(W,H0,cx,H0-1,0),eg=y=>-34*Math.sin(kis(y/430)*3.1416)*(1-.25*y/430)+11*Math.sin(y/62+1),w=y=>30+24*Math.pow(1-kis(y/150),2.2)+16*Math.pow(kis(y/470),4)+(noise(y/38,3,9)-.5)*15;
  // kökler: gövdeden kemer yapıp çıkar, toprağa dalar
  for(const[x0,y0,X,yk,z,k,s]of[[-10,74,-176,20,4,19,1],[-8,48,-108,16,22,15,2],[4,82,168,22,2,20,3],[6,46,98,14,24,14,4],[-6,36,-40,6,30,13,5],[8,34,54,6,28,12,6]]){let p=null;for(let i=0;i<=14;i++){const q=i/14,x=x0+(X-x0)*q+Math.sin(q*7+s*2)*6*q,y=y0*Math.pow(1-q,1.7)+yk*Math.sin(q*3.1416)*.6+(noise(i*.8,s,4)-.5)*13*q-11*q*q,n=[eg(0)*.2+x,y,z*(1-q*.4)];if(p)Hn.boru(p,n,k*(1-(i-1)/14*.72),k*(1-q*.72),M.TAS,{s:s*20+i});p=n}}
  Hn.kabart((x,y)=>{const k=w(y)*(1+(noise(y/13,x>eg(y)?4:7,3)-.5)*.16),u=(x-eg(y))/k;if(Math.abs(u)>1)return null;const a=Math.asin(kis(u,-1,1)),d=a*1.9+y/88+noise(y/60,a*1.4,5)*1.5,ka=Math.abs(((d%1)+1)%1-.5)*2;let z=k*.8*Math.sqrt(1-u*u)+Math.pow(ka,.7)*9*(1-Math.abs(u)*.5)+(fbm(x/15,y/26,3,3)-.5)*8,al=(fbm(a*3,y/44,8,2)-.5)*.5-(ka<.13?.3:0);
   const bd=Math.hypot((x-eg(250)-6)*1.05,(y-250)*.72);if(bd<17){z-=(1-bd/17)*17;al-=.55*(1-bd/17)}else if(bd<25)z+=5*(1-(bd-17)/8);
   if(Math.abs(fbm(x/70+4,y/20,2,2)-.5)<.010){z-=4;al-=.3}return[z,M.TAS,al]},-cx,0,cx,H0);
  for(const[y,s,l,h,r0]of[[318,-1,62,46,14],[214,1,40,30,10],[384,1,34,40,9]]){let p=[eg(y)+s*18,y,8],r=r0;for(let i=1;i<=4;i++){const q=i/4,n=[eg(y)+s*(18+l*q),y+h*Math.pow(q,1.5),10];Hn.boru(p,n,r,r-r0*.14,M.TAS,{s:y+i,...(i==4?{kirik:8}:{})});p=n;r-=r0*.14}}
  const t=new Tuval(W,H0);t.res(nes(Hn,P(.36),{rim:1,rimAz:.1}),cx,H0-1);t.yaz('ayak_1.png')}
 {const W=230,H0=500,cx=W/2,H=new Hacim(W,H0,cx,H0-1,0),r=rng(31);let y=-6;// kırık kaya katları: köşeli, eğik, aralarında koyu derz
  const T=[[92,84,2],[66,58,-9],[74,46,7],[50,70,-4],[62,52,9],[42,50,-3],[58,64,4],[66,60,0],[50,60,0]];T.forEach(([w,h,x0],i)=>{const e=r(-.12,.12),k=[r(.08,.3),r(.06,.26),r(.06,.3),r(.08,.28)],y0=y;H.kabart((px,py)=>{const x=px-x0,v=(py-y0-x*e)/h;if(v<0||v>1)return null;const sol=x<0,kk=v<.5?(sol?k[0]:k[1])*Math.max(0,1-v/.32):(sol?k[2]:k[3])*Math.max(0,(v-.62)/.38),ge=w*(1-kk)*(1+(noise(py/9,sol?i:i+20,3)-.5)*.10),u=x/ge;if(Math.abs(u)>1)return null;const q=Y.kaya(px+i*217+900,2000-py),kn=Math.min(1-Math.abs(u),v*h/ge,(1-v)*h/ge);return[q[0]*.42+Math.min(1,kn*3.4)*13+(u<-.35?(u+.35)*12:u>.25?-(u-.25)*26:0)+i%2*2,M.TAS,q[2]*.8+(v>.9?.18:0)-(v<.12?.3:0)]},-cx,Math.max(0,y0-14)|0,cx,Math.min(H0-1,y0+h+14)|0);y+=h-1});
  const t=new Tuval(W,H0);t.res(nes(H,P(.36),{rim:1,rimAz:.1}),cx,H0-1);t.yaz('ayak_2.png')}
 {const W=200,H0=500,cx=W/2,H=new Hacim(W,H0,cx,H0-1,.05);for(const[x0,x1,z,s]of[[-34,-24,-16,3],[36,27,-16,4],[-56,-40,12,5],[54,40,12,6]])H.boru([x0,-4,z],[x1,H0+4,z],8.5,7,M.AHSAP,{s});
  for(const[y,h,s]of[[40,92,1],[158,86,-1],[270,80,1],[372,70,-1]]){H.boru([-58*s*(1-y/1900),y,17],[56*s*(1-y/1900),y+h,17],4.6,4.2,M.AHSAP,{s:y,...(y==158?{kirik:40}:{})});H.boru([-60,y-6,20],[60,y-3,20],4.4,4.4,M.AHSAP,{s:y+2})}
  for(const y of[34,152,264,366])for(const k of[-1,1])for(const j of[-5,0,5])H.boru([k*(52-y*.03)-9,y+j,22],[k*(52-y*.03)+9,y+j+2,22],2,2,M.IP);
  const t=new Tuval(W,H0);t.res(nes(H,P(.46),{rim:1}),cx,H0-1);t.yaz('ayak_3.png')}},
iz(){// kayanın içinde sessiz izler: kayadan yalnız bir iki basamak ayrılır
 const PK=puslaM({[M.TAS]:mlz(['#0c2c37','#143c48','#1d4c57'],['#2a5f67','#3f7a7b','#5f978c'],'#7fae9b','#05161c'),[M.AHSAP]:mlz(['#0f2a32','#1a3c43','#274d50'],['#375f5c','#4d776a','#6d937b'],'#8fae8d','#05161c'),[M.IP]:mlz(['#1c3c42','#2c4a4a'],['#466660','#5a7a6c'],'#8fae8d')},'#103b48',.58);
 const k=(ad,W,Hh,f)=>{const H=new Hacim(W,Hh,W/2,Hh/2,.1);f(H);const b=nes(H,PK,{rimAz:.5,rim:1,ort:.36});const r=noise;for(let y=0;y<Hh;y++)for(let x=0;x<W;x++){const g=Math.min(x,y,W-1-x,Hh-1-y)/26,m=fbm(x/34,y/26,W,2);if(kis(g)*1.2<by(x,y)||m<(ad=='iz_kok'?.2:.34))b.d[(y*W+x)*4+3]=0}// bir bölümü kayanın içinde kalır
  const t=new Tuval(W,Hh);const c=R('#0a2934');t.res(b,W/2,Hh/2);const o=new Tuval(W,Hh);for(let y=0;y<Hh;y++)for(let x=0;x<W;x++)if(t.d[(y*W+x)*4+3])for(const[dx,dy]of[[2,2],[1,2],[3,3],[-1,1]])o.koy(x+dx,y+dy,c);o.res({d:t.d,w:W,h:Hh,ox:0,oy:0},0,0);o.yaz(ad+'.png')};
 k('iz_teker',250,190,H=>{const g=26*Math.PI/180;H.halka?0:0;for(let i=0;i<40;i++){const a=i/40*6.283,b=(i+1)/40*6.283;if(a>.3&&a<1.5)continue;H.boru([Math.cos(a)*92,Math.sin(a)*70,0],[Math.cos(b)*92,Math.sin(b)*70,0],8,8,M.AHSAP,{s:i})}for(let i=0;i<7;i++){const a=i/7*6.283+.4;H.boru([0,0,0],[Math.cos(a)*88,Math.sin(a)*66,0],5,4,M.AHSAP,{s:i+50,...(i==2?{kirik:30}:{})})}H.boru([0,0,-6],[0,0,14],15,13,M.AHSAP,{bas:1})});
 k('iz_kaburga',330,190,H=>{H.boru([-140,34,0],[130,52,0],8,7,M.TAS,{s:2});for(let i=0;i<11;i++)H.boru([-136+i*25,35+i*1.6,3],[-128+i*25,37+i*1.6,3],11,10,M.TAS,{s:i});for(let i=0;i<8;i++){const x=-104+i*29,l=62+26*Math.sin(i/7*3.14);let p=[x,36+i*1.6,4];for(let j=1;j<=7;j++){const q=j/7,n=[x+18*Math.sin(q*2.6)-q*14,36+i*1.6-l*q,4+16*Math.sin(q*3.1)];if(!(i==5&&j>4))H.boru(p,n,5.4-q*2.6,5.2-q*2.6,M.TAS,{s:i*9+j});p=n}}});
 k('iz_zincir',300,150,H=>{let x=-128,y=34;for(let i=0;i<8;i++){const d=i%2,e=-.28+.05*i;const n=d?6:16;const c=[x,y];if(d)H.boru([x-15,y+4,3],[x+15,y-5,3],5,5,M.TAS,{s:i});else for(let k=0;k<18;k++){const a=k/18*6.283,b=(k+1)/18*6.283,f=q=>{const u=Math.cos(q)*24,v=Math.sin(q)*14;return[c[0]+u*Math.cos(e)-v*Math.sin(e),c[1]+u*Math.sin(e)+v*Math.cos(e),0]};H.boru(f(a),f(b),5,5,M.TAS,{s:k})}x+=33;y-=9-i*1.4}});
 k('iz_kok',300,230,H=>{const r=rng(6),kol=(x,y,a,L,w,n)=>{const N_=9;for(let i=0;i<N_;i++){a+=r(-.32,.32);const X=x+Math.cos(a)*L/N_,Y_=y+Math.sin(a)*L/N_;H.boru([x,y,0],[X,Y_,0],Math.max(1,w*(1-i/N_)),Math.max(1,w*(1-(i+1)/N_)),M.AHSAP,{s:i+n*20});x=X;y=Y_;if(n&&(i==3||i==6))kol(x,y,a+(i==3?.7:-.7),L*.55,w*.55,n-1)}};kol(-46,112,-1.35,200,9,2);kol(6,112,-1.0,150,6,2);kol(40,112,-1.7,90,4,1)})},
ot(){const k=(ad,Lt,en,W,H,ax,ay)=>{const t=new Tuval(300,140);for(const[dx,h,n,s,kl]of Lt)D.tutam(t,130+dx,120,h,.42,PL.ot,s,{n,rim:PL.otUc,kal:kl||2.6,en:en||.6,az:.32});yaz(t,ad,130,120,W,H,ax,ay)};
 k('ot_2',[[-22,20,11,21],[-6,30,14,22],[12,26,13,23],[27,17,9,24]],.6,90,40,40,34);k('ot_3',[[-34,24,12,31],[-17,38,15,32,2.8],[3,43,16,33,2.8],[21,33,14,34],[37,21,10,35]],.6,120,54,55,48);k('ot_4',[[-6,44,14,41,2.8],[8,56,15,42,3],[18,34,11,43]],.46,96,66,34,60);{const t=new Tuval(300,140);for(const[dx,h,n,s]of[[-30,16,9,61],[-10,27,12,62],[10,22,11,63],[28,14,8,64]])D.tutam(t,130+dx,120,h,.42,['#0f0d0d','#241b17','#3d2f26','#5e4a39'],s,{n,rim:'#8a6f52',kal:2.4,en:.55,az:.2});yaz(t,'ot_6',130,120,110,40,48,34)}k('ot_5',[[-64,18,10,51],[-46,29,13,52],[-27,24,11,53],[-8,35,15,54],[13,27,12,55],[32,33,14,56],[52,21,10,57],[67,14,8,58,2]],.6,170,46,84,40)},
on(){// en önde koyu ot: dövüşün altında kalır, ayağı kapatmaz
 const L=3840,H=90,t=new Tuval(L,H,L),r=rng(17);for(let k=0;k<150;k++){const x=r(0,L),q=fbm(x/240,3,5,2);if(q<.42)continue;D.tutam(t,x,H+4,r(26,40)+q*34,.40,r()<.25?['#0c0b0c','#1a1412','#2c211b']:['#0b2029','#123039','#1f4344'],k*3,{n:9,rim:r()<.5?'#c39a45':'#5b6d4c',kal:3,en:.5,az:.22})}t.yaz('grass_front.png')},
kul(){for(const[ad,w,h,W,H,ax,ay,s]of[['kul_yigini_1',84,15,168,31,84,21,21],['kul_yigini_2',46,6,92,19,46,9,33]]){const t=new Tuval(260,80);kulDip(t,130,60,w,h,s);yaz(t,ad,130,60,W,H,ax,ay)}}};
for(const k of process.argv.slice(2).length?process.argv.slice(2):Object.keys(is)){const z=Date.now();is[k]();console.log(k,Date.now()-z,'ms')}
