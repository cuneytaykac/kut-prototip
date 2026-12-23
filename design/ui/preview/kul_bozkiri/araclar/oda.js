// İlk oda: dört sahnede aynı ölçüler (1 birim = 4 px). Tepe, bozkır sırası, yar, kesit, çukur, ot, karakter.
const X=require('./renk.js'),path=require('path'),fs=require('fs');const{hash,noise,fbm,rng,kis,sm,K,kt,isikKenar,dalga,by,karis,W,H,R}=X;
const GY=868,PLAT=[92,408,692],CUK=[1420,1606],YAR=568,CIRAK=[610,GY],KOR=[[985,GY,'vur'],[1262,GY,'dur']];
// uzak tepeler: iki yüzlü, dibi pusa karışır
function tepe(t,{f,taban,m,lx,pus,s=1,x0=0,x1=W,rim=true,pg=.75,pb=70}){pus=R(pus);for(let x=x0;x<x1;x++){const h=f(x);if(h<=0)continue;const e=(f(x+9)-f(x-9))/18;for(let y=Math.ceil(taban-h);y<taban+8;y++){const d=y-(taban-h);let v=.45-lx*e*.75+(fbm(x/120+y/70,y/46,s,3)-.5)*.42;if(d<14)v+=.08;if(rim&&d<2&&-lx*e>-.12)t.koy(x,y,m[15]);else t.ton(x,y,v,m,6,.5);const q=kis((d-h*.25)/(pb+h*.5))*pg;if(q>0)t.kars(x,y,pus,q,6)}}}
const kurgan=(cx,R0,h,s=1)=>x=>{const q=(x-cx)/R0;return Math.abs(q)>=1?0:h*Math.pow(Math.cos(q*1.5708),1.25)+dalga(x,s,80,h*.03)*(1-q*q)};
// ot: dipten uca renk değiştiren, uca doğru incelen sap
function sap(t,x,y,h,eg,m,a,b,kal,parla){let px=x;const n=Math.max(3,h*1.15|0);for(let k=0;k<n;k++){const q=k/n,yy=y-h*(q-Math.min(.5,Math.abs(eg)*.26)*q*q);px=x+eg*h*q*q*.85;const c=parla&&q>.62?m[15]:m[Math.round(kis(a+(b-a)*q,0,14))];const g=kal*(1-q);for(let i=0;i<Math.max(1,g);i++)t.koy(px+i,yy,c)}return[px,y-h*(1-Math.min(.5,Math.abs(eg)*.26))]}
function ot(t,x,y,r,{n=14,boy=30,yel=.5,m,kal=1.7,en=.5,a=2,b=10,parla=.3,basak=0}){for(let k=0;k<n;k++){const u=r(-1,1),f=k/n,h=boy*r(.5,1.12)*(1-.42*Math.abs(u)),eg=yel*r(.5,1.4)+u*.55*(1-Math.min(.8,Math.abs(yel)*.5)),p=r()<parla*(.3+f);const[ux,uy]=sap(t,x+u*boy*en*.6,y+2,h,eg,m,a+f*2,b+f*2.5,kal,p);if(basak&&r()<basak)for(let i=0;i<4;i++){t.koy(ux-Math.sign(yel)*i*.8,uy+i*1.3,p?m[15]:m[12]);t.koy(ux-Math.sign(yel)*i*.8+1,uy+i*1.3,m[11])}}}
// bozkır sırası: sırtı otlu, gövdesi temiz renk; altı bir sonraki sıraya koyulaşır
function sira(t,{y,amp=[8,3],per=[420,110],s=1,m,om,boy=12,sik=1,yel=.5,ton=[.8,.35],der=60,kul=null,kulOr=.55,pus=null,pg=0,ust=true,parla=.35,leke=.12,isR=null}){t.iz=1;if(isR)isR=R(isR);const f=x=>y+dalga(x,s,per[0],amp[0],per[1],amp[1]),r=rng(s+77);
 for(let x=0;x<W;x++){const h=f(x);for(let j=Math.ceil(h);j<GY+30;j++){const d=j-h;let v=ton[0]+(ton[1]-ton[0])*kis(d/der)+(fbm(x/150+j/50,j/17,s,3)-.5)*.34,mm=m;const lk=fbm(x/130+j/40,j/12+s,s+15,3);if(lk>.57)v-=kis((lk-.57)*14)*leke;if(kul){const k=fbm(x/190+d/60,d/20+s,s+5,3);if(k>kulOr){mm=kul;v=.62+(k-kulOr)*2.2-(k<kulOr+.018?.32:0)-(lk>.57?kis((lk-.57)*14)*leke:0)}}t.ton(x,j,v,mm,7,.5);if(isR&&lk>.555)t.kars(x,j,isR,kis((lk-.555)*9,0,.62),5);if(pus&&pg)t.kars(x,j,R(pus),pg*(1-kis(d/der)*.6),6)}}
 if(isR)for(let k=0;k<70;k++){const x=r(0,W),d=r(2,der),h=f(x)+d;if(fbm(x/130+h/40,h/12+s,s+15,3)<.52)continue;const w=r(2,3+d*.13+(y-690)*.05);for(let j=0;j<w*.6;j++)for(let i=-w+j*.6;i<w-j*.9;i++)t.koy(x+i,h-j,j>w*.6-1.3?R(m[8]):karis(isR,m[2],.12))}
 if(!om)return f;const N=W*.42*sik|0;const D=[];for(let k=0;k<N;k++){const x=r(-10,W+10);if(noise(x/90,3,s+9)<.5)continue;D.push([x,r()<.8?r(0,3):r(3,der*.8)])}D.sort((a,b)=>a[1]-b[1]);
 for(const[x,d]of D){const yy=f(x)+d;const bb=boy*(1+d/der*.5)*(.2+1.5*(noise(x/90,3,s+9)-.35));for(let k=0;k<3;k++)sap(t,x+r(-bb,bb)*.4,yy+1,bb*r(.5,1.15),yel*r(.5,1.3),om,3,11,boy>9?1.8:1.2,r()<parla)}return f}
// yar dokusu: kalın kül ve taş tabakaları, blok blok, temiz yüz
const TB=(()=>{const r=rng(12),a=[0];for(let k=0;k<60;k++)a.push(a[k]+(k%3==1?r(16,28):r(34,74)));return a})();
const tabaka=w=>{w+=300;let k=0;while(TB[k+1]<=w)k++;return[k,w-TB[k],TB[k+1]-TB[k]]};
let LX=-1;const isikYonu=v=>{LX=v};
// aşınmış kül yarı: iri dikey sırtlar (ışıklı ve gölgeli yan), arada sert tabakanın kırık çıkıntısı, bir iki yanık kuşak
function yarTon(x,y,s){const w=y+dalga(x,s,340,15,90,5,24,2),[k,dt,h]=tabaka(w),t=dt/h,yum=hash(k,9,s)<.36,bx=x+dalga(y,s+3,150,16,52,6)+k*9;const f=q=>noise(q/62,k*.22,s+4)+.38*noise(q/24,k*.5,s+5);let v=.46-Math.sign(LX)*(f(bx+5)-f(bx-5))*.86+(f(bx)-.7)*.26;
 if(yum)v-=.13+(t<.24?.12:0);else{if(dt<5&&noise(x/64,k,s+6)>(s==51?.62:.5)+dt*.02)v+=s==51?.2:.26;else if(t>.78)v-=.12}if(hash(k,3,s)>.86)v-=.2;
 return v}
const cik=(y,x,s)=>{const[k,dt,h]=tabaka(y+dalga(x,s,340,15,90,5));const f=q=>(hash(q,9,s)<.36?-9:5)+(hash(q,6,s)-.5)*8;const t=kis((dt-h+7)/7);return f(k)+(f(k+1)-f(k))*t+(noise(y/9,k,s)-.5)*2.5};
const solK=y=>CUK[0]-4+cik(y,CUK[0],51)-(y<GY+20?-9+(y-GY)*.3:0)-kis((y-GY)/210)*14,sagK=y=>CUK[1]+8-cik(y,CUK[1],52)-(y<YAR+22?16-(y-YAR)*.5:0)+kis((y-GY)/210)*14;
const ustY=x=>x>CUK[1]-30?YAR+dalga(x,41,80,3,13,1.2):GY+dalga(x,5,120,2.4,17,1.2);
// kül örtüsü: ışıklı ince üst hat, kirli renkli gövde, is ve kömür
function ortu(t,x,y,d,c,m){const is=noise(x/88,1,75);if(d<2)return t.koy(x,y,is>.84&&noise(x/3.4,1,76)>.5?m[9]:m[15]);let v=d<5?.86:.74-(d/c)*.62+(noise(x/34+d/8,d/5,17)-.5)*.3;if(is>.62)v-=(is-.62)*1.5*(1-kis(d/c)*.3);if(noise(x/6,y/3,72)>.84)v-=.22;if(d>c-2)v=.02;t.ton(x,y,v,m,7,.5)}
function kesit(t,S){isikYonu(S.L[0]);const M=S.m,lx=S.L[0],[a,b,py]=PLAT,pd=R(S.cukur[1]);
 // çukur boş: arka kenar ince ışıklı, altı pusa erir
 for(let x=CUK[0]-40;x<CUK[1]+40;x++){const y0=GY+7+dalga(x,44,46,5,9,2.5);for(let y=Math.ceil(y0);y<H;y++){const d=y-y0;if(d<2){t.koy(x,y,M.kul[12]);continue}// dip yok: gölge aşağıda pusa erir
   let q=kis((d-4)/200);q=Math.pow(q,.8)*.96+(fbm(x/60,y/24,93,2)-.5)*.16*q;{const dl=x-solK(y),dr=sagK(y)-x,ic=dl<15+dalga(y,95,26,5)?.62:dr<11+dalga(y,96,22,4)?(lx<0?-.3:.4):0;if(ic>0)q*=1-ic;else if(ic<0)q=q*.7+.26;t.koy(x,y,karis(S.cukur[0],S.cukur[1],Math.floor(kis(q)*9+by(x,y)*.9)/9))}}}
 for(let x=0;x<W;x++){const sy=Math.round(ustY(x));for(let y=sy;y<H;y++){const sol=x<=solK(y),sag=x>=sagK(y);if(!sol&&!sag)continue;const d=y-sy,c=17+9*noise(x/40,1,17)+noise(x/7,y/7,19)*5;const du=sol?solK(y)-x:x-sagK(y);if(d<c&&du>=0){ortu(t,x,y,d,c,M.kul);continue}
   let v=yarTon(x,y,sag?52:51);if(d<c+7)v-=.24;
   if(sag){const ust=kis(1-(y-GY+30)/120);v+=.1*ust+(lx<0?.26:-.1)*kis(1-du/110)*(.35+.65*ust);v-=kis((y-GY)/190)*.4;if(lx<0&&du<2.4&&noise(y/26,3,8)>.25&&y<GY+90)t.koy(x,y,M.yar[15]);else t.ton(x,y,v,M.yar,7,.45)}
   else{v-=.1+kis((d-24)/170)*.34;if(du<2&&noise(y/22,4,8)>(lx>0?.3:.62)&&y<GY+100)t.koy(x,y,M.kesit[lx>0?14:10]);else t.ton(x,y,v,M.kesit,7,.45)}
   if(du<46)t.kars(x,y,pd,kis((y-GY-110)/150)*(1-du/52)*.6,7)}}
 // platform: rüzgârın oyduğu kül yarı
 const g=new K(b-a+60,GY-py+8,a-30,py-4);for(let y=py-3;y<GY+4;y++){const q=(y-py)/(GY-py),en=q<.17?1:q<.5?1-.24*Math.sin((q-.17)/.33*1.57):.76+.36*Math.pow((q-.5)/.5,2);const o=(a+b)/2+3,Y=(b-a)/2,sl=o-Y*en-cik(y,a,53)*.7,sr=o+Y*en+cik(y,b,54)*.7;for(let x=Math.floor(sl);x<sr;x++){const sy=Math.round(py+dalga(x,65,60,2.5,11,1.2));if(y<sy)continue;const d=y-sy,c=15+7*noise(x/26,2,66)+noise(x/5,y/5,67)*4;if(d<c){ortu(t,x,y,d,c,M.kul);continue}const u=(x-sl)/(sr-sl);let v=yarTon(x+700,y+40,53)+.12+lx*(u-.5)*.62*(1)-(d<c+8?.24:0)-(q>.17&&q<.42?.1:0);if((lx<0&&x-sl<2.2||lx>0&&sr-x<2.4)&&noise(y/24,5,8)>.22){t.koy(x,y,M.yar[15]);continue}t.ton(x,y,v,M.yar,7,.45)}}
 // yar dudağından sarkan kök ve kuru ot
 {const r=rng(19);for(let k=0;k<74;k++){const sg=r()<.62,x=sg?r(CUK[1]+14,W):r(a+14,b-14),y0=(sg?YAR:py)+r(15,24),n=r(10,sg?64:30);let px=x;for(let q=0;q<n;q++){px+=Math.sin(q*.12+k)*.35+r(-.35,.35);t.koy(px,y0+q,M.yar[q<n*.6?2:4]);if(q<n*.3)t.koy(px+1,y0+q,M.yar[1])}}
  for(let k=0;k<16;k++){const x=r(CUK[1]+40,W-20),y=YAR+r(90,430);ot(t,x,y,r,{n:7,boy:r(12,24),yel:S.yel,m:S.m.ot,parla:.4})}}
 // gömülü taş ve kömür
 const r=rng(8);for(let k=0;k<34;k++){const x=r(0,W);if(x>CUK[0]-50&&x<CUK[1]+40)continue;const w=r(12,46)|0,o=X.kaya(w,w*.66|0,k+90,{lo:x>CUK[1]?3:2,hi:x>CUK[1]?11:9,n:8,taban:.25,puruz:.06});isikKenar(o,S.L[0]*.6,-1,{w:1,koyu:2,i1:x>CUK[1]?12:10,ek:0});const y=(x>CUK[1]?YAR:GY)+r(48,x>CUK[1]?420:180);if(y<H)t.bas(o,x,y,x>CUK[1]?M.yar:M.kesit)}
 for(let k=0;k<150;k++){const x=r(0,W);if(x>CUK[0]-16&&x<CUK[1]+8||noise(x/80,1,21)<.52)continue;const w=r(5,17)|0,o=X.kaya(w+3,Math.max(4,w*.62|0),k+300,{lo:0,hi:7,n:7,taban:.4,puruz:.05});isikKenar(o,S.L[0],-1,{w:1,koyu:0,i1:13,ek:0});t.bas(o,x,ustY(x)-w*.3+r(-1,8),M.komur)}}
function otlar(t,S){const r=rng(S.tohum||5),[a,b,py]=PLAT,O=(x,y,n,boy,o={})=>ot(t,x,y,r,{n,boy,yel:S.yel,m:S.m.ot,parla:.34,basak:S.basak||0,...o});
 for(let x=6;x<W;x+=r(20,70)){if(x>CUK[0]-14&&x<CUK[1]+12)continue;const duz=x>470&&x<1370,bb=duz?r(8,17):r(18,40);if(noise(x/100,1,88)<(duz?.45:.3))continue;O(x,ustY(x)+1,duz?6:12,bb)}
 for(let x=a+16;x<b-12;x+=r(26,54))O(x,py+2,8,r(12,24));
 for(const[x,bo,n]of[[a+8,44,18],[b-16,38,16],[1392,40,18],[CUK[1]+12,50,20],[CUK[1]+52,66,24],[1852,74,26],[1782,50,18],[446,46,20],[36,70,26],[80,44,16]])O(x,(x>a&&x<b?py:ustY(x))+2,n,bo)}
// ön: alt köşelerde koyu ot kümesi, orta boş
function on(t,S){const r=rng(31);for(const[x0,x1,b]of[[-20,360,120],[1640,1940,130],[360,620,62],[1180,1400,56]])for(let x=x0;x<x1;x+=r(16,40)){const q=Math.min(1,Math.min(x-x0+60,x1-x+60)/140);ot(t,x,1096,r,{n:12,boy:b*q*r(.6,1.1),yel:S.yel,m:S.m.on,kal:3,a:0,b:6,parla:.2})}}
// parlayan kül
function kulUcus(t,S,n=150){const r=rng(61),c=S.zerre.map(R);for(let k=0;k<n;k++){const x=r(W),y=r(20,GY-6),z=r();if(!S.yildiz&&y<560&&r()<.86)continue;if(x>560&&x<1340&&y>655)continue;const q=z>.93?3:z>.6?2:1,i=c[k%c.length];if(q==3){for(let j=0;j<3;j++)for(let e=0;e<3;e++)if(j==1||e==1)t.koy(x+e,y+j,i);t.kar(x-1,y+1,i,.5);t.kar(x+3,y+1,i,.5);t.kar(x+1,y-1,i,.5);t.kar(x+1,y+3,i,.5)}else for(let j=0;j<q;j++)for(let e=0;e<q+(z>.8);e++)t.kar(x+e,y+j,i,q==1?.7:.95)}}
// nesnenin ovaya düşen gölgesi: silueti ters yöne yatır
function golge(t,o,x,taban,c,{kx,ky,guc=.5}){c=R(c);t.gl.push([o,x,taban,c,kx,ky,guc])}
// gölgeler bütün sıralar çizilince düşer; nesnelerin üstüne binmez
function golgeDus(t){for(const[o,x,taban,c,kx,ky,guc]of t.gl){const son=o.h*Math.abs(ky);for(let j=0;j<son;j++)for(let i=-o.h*Math.abs(kx)-4|0;i<o.w+o.h*Math.abs(kx)+4;i++){const h=j/Math.abs(ky),X0=i-h*kx,yy=o.h-1-h|0;if(X0<0||X0>=o.w||yy<0||!o.b[yy*o.w+(X0|0)])continue;const Y=taban+j;if(Y<GY+4&&x+i>=0&&x+i<W&&t.e[Y*W+x+i|0]==1)t.kars(x+i,Y,c,guc*(1-.45*j/son),6)}}}
// ---- karakterler
const G=path.join(__dirname,'kare/'),M=JSON.parse(fs.readFileSync(G+'kareler.json')),RS={idle:X.pngOku(G+'cirak_idle.png'),k_idle:X.pngOku(G+'kormos_idle.png'),k_attack:X.pngOku(G+'kormos_attack.png'),k_goz:X.pngOku(G+'kormos_attack_eye_glow.png')};
// kare değişmez; üstüne ortam rengi ve ışığa bakan kenar eklenir
function karele(t,im,k,m,fx,fy,S,{ek=0}={}){const X0=Math.round(fx-m.ox),Y0=Math.round(fy-m.oy),A=(x,y)=>x<0||y<0||x>=m.w||y>=m.h?0:im.d[((y*im.w)+k*m.w+x)*4+3];const tn=R(S.ortam),rc=R(S.m.kul[15]),g=S.kisi||[Math.sign(S.L[0]),-1];
 for(let y=0;y<m.h;y++)for(let x=0;x<m.w;x++){const s=((y*im.w)+k*m.w+x)*4,a=im.d[s+3]/255;if(a<.02)continue;const i=x+X0,j=y+Y0;if(i<0||j<0||i>=W||j>=H)continue;const d=(j*W+i)*4;if(ek){for(let c=0;c<3;c++)t.d[d+c]=Math.min(255,t.d[d+c]+im.d[s+c]*a*ek);continue}
  let c=[im.d[s],im.d[s+1],im.d[s+2]];const L=(c[0]*.3+c[1]*.59+c[2]*.11)/255;c=c.map((v,q)=>v*(1-S.ortamG)+S.ortamG*(v*.45+tn[q]*(.12+.62*L)));if(a>.6&&A(x+g[0],y+g[1])<90)c=c.map((v,q)=>v+(rc[q]-v)*S.kenarG);else if(a>.6&&A(x+g[0]*2,y+g[1]*2)<90)c=c.map((v,q)=>v+(rc[q]-v)*S.kenarG*.4);for(let q=0;q<3;q++)t.d[d+q]=t.d[d+q]*(1-a)+c[q]*a}}
function kisiler(t,S){const gl=(x,w)=>{const kx=S.golgeX*w;for(let j=-2;j<9;j++)for(let i=-w-Math.abs(kx);i<w+Math.abs(kx);i++){const q=Math.hypot((i-kx*.5)/(w+Math.abs(kx)*.5),(j-2)/7);if(q<1)t.kars(x+i,GY+j,R(S.m.kul[1]),.75*(1-q*q),5)}};gl(610,34);gl(985,56);gl(1262,56);
 const KD={w:172,h:184,ox:101,oy:172},KV={w:276,h:264,ox:157,oy:254.5};karele(t,RS.k_attack,5,KV,985,GY+1,S);karele(t,RS.k_goz,5,KV,985,GY+1,S,{ek:1});karele(t,RS.k_idle,4,KD,1262,GY+1,S);karele(t,RS.idle,M.idle.kare[0],M.idle,610,GY+1,S)}
module.exports={GY,PLAT,CUK,YAR,tepe,kurgan,sap,ot,sira,kesit,otlar,on,kulUcus,golge,golgeDus,kisiler,ustY};
