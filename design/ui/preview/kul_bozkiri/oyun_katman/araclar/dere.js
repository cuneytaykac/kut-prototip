// Kuru dere: arkadaki toprak duvar, duvarın üst dudağı ve çatlamış çamur taban. zemin.js çağırır.
// Duvar derinliğe göre çizilir (0: derenin üst kenarı, 256: tabanı), sonra UST_SATIR kadar kaydırılıp yazılır; çünkü oyun resmi dünya yüksekliğine göre döşer.
const O=require('./ortak.js'),{rng,kis,sm,karis,R,by,hash,noise,Tuval,karo,mod}=O;const PX=2048,PY=256,UST_SATIR=192;
// koyudan açığa tonlar. Gölge yanı soğuk, ışık yanı külrengi; ova sarısından uzak
const RR=q=>q.map(R),RAMPA={toprak:RR(['#2a343a','#3b4446','#4f5250','#645f56','#7a705f','#90836b','#a6977a','#bbab8a']),kil:RR(['#38403f','#50504a','#6a6154','#84735e','#9d886c','#b39c7b','#c6b08c','#d7c49e']),kul:RR(['#222d35','#303b41','#40494b','#525755','#656760','#79786c','#8e8b7b','#a39f8b']),
 mil:RR(['#344046','#495253','#5f6460','#77776d','#8e8b7c','#a29d8b','#b5af9a','#c8c1a9']),cakil:RR(['#2e393e','#434b4c','#5a5c57','#726e63','#898170','#9d937e','#b1a58d','#c4b79c']),tas:RR(['#303f48','#465357','#5d6767','#757b76','#8d9085','#a2a294','#b6b3a2','#cac4b0']),
 kemik:RR(['#454b4a','#605f56','#7d7867','#9a927b','#b3a98d','#c8bd9d','#d8ccaa','#e4d9b7']),kok:RR(['#222b2f','#343a39','#494a43','#605a4c','#786c56','#8f7f62','#a59271','#b8a582'])},AD=Object.keys(RAMPA);
function duvar(){const{N,F}=karo(PX,1024),n=PX*PY,Z=new Float32Array(n),A=new Float32Array(n),MM=new Uint8Array(n),ix=(x,y)=>y*PX+mod(x,PX);
 const KT=[[-40,'toprak',5,-.02],[38,'kil',11,.02],[86,'kul',1,-.06],[97,'mil',5,.0],[140,'cakil',2,-.03],[166,'kil',10,-.01],[219,'mil',4,-.03]];
 const dal=x=>(N(x,1,680,1024,11)-.5)*34+(N(x,2,205,1024,12)-.5)*18,sn=(k,x)=>KT[k][0]+dal(x)*(k==0?0:1)+(N(x,3+k*9,290,1024,20+k)-.5)*30+(N(x,3+k*9,110,1024,70+k)-.5)*17+(N(x,4+k*9,31,1024,30+k)-.5)*5+(N(x,5+k*9,9,1024,40+k)-.5)*2.4;
 for(let x=0;x<PX;x++){const b=KT.map((_,k)=>sn(k,x));for(let k=1;k<b.length;k++)b[k]=Math.max(b[k],b[k-1]);
  for(let y=0;y<PY;y++){let k=0;while(k+1<b.length&&y>=b[k+1])k++;const u=y-b[k],v=(b[k+1]??999)-y,m=KT[k],i=ix(x,y);
   // suyun oyduğu dik oluklar: yüzey düz durmasın
   const ol=(F(x+(N(x,y,300,60,13)-.5)*30,y,150,420,14,2)-.5)*88+(N(x+(N(x,y,90,40,15)-.5)*16,y,46,240,16)-.5)*13;
   let z=m[2]*sm(kis(Math.min(u,v)/4))+ol+(F(x,y,30,16,50+k,2)-.5)*7,a=m[3]+(F(x,y,150,26,60+k,3)-.5)*.34;
   if(m[1]=='mil'){const l=Math.sin((u+(N(x,y,60,24,17)-.5)*11)*.86),g=kis((N(x,y,170,12,19)-.44)*6);a+=l*.045*g}
   if(m[1]=='cakil'){const g=F(x,y,11,7,18,2);if(g>.56){z+=(g-.56)*13;a+=.03}}
   if(k&&u<1.6)a+=m[2]>8?.13:-.05;if(v<2.2&&m[2]>8)a-=.10;
   Z[i]=z;A[i]=a;MM[i]=AD.indexOf(m[1])}}
 // kuruma çatlakları: yalnız kil katında, kısa ve seyrek
 {const r=rng(12);for(let q=0;q<15;q++){const alt=r()<.6,x0=r(PX),y0=alt?r(168,176):r(41,47),b=r(18,40),e=r(-.4,.4),w=r(1.1,2.3);for(let y=0;y<b;y++){const t=y/b,X=x0+e*y+(noise(y/7,q,71)-.5)*9,g=w*(1-t)**.7+.3;for(let d=-3;d<=3;d++){const Y=Math.round(y0+dal(x0)+y);if(Y<0||Y>=PY)continue;const i=ix(Math.round(X)+d,Y);if(AD[MM[i]]!='kil')continue;if(Math.abs(d)<g){Z[i]-=4;A[i]-=.17}else if(d<0&&d>-g-1.4)A[i]+=.05}}}}
 // duvardan dökülüp dibe yığılan toprak: alçak, sakin
 for(const[cx,en,by_]of[[120,150,44],[690,120,34],[1330,170,50],[1700,120,38],[2010,95,28]])for(let i=-en;i<=en;i++){const h=by_*Math.pow(1-Math.abs(i)/en,1.25)*(.86+.3*noise(i/19,cx,4));for(let y=Math.max(0,PY-Math.ceil(h));y<PY;y++){const k=ix(cx+i,y),u=y-(PY-h);Z[k]=26+Math.min(u,16)*.5-(Math.abs(i)/en)*8+(F(cx+i,y,15,9,91,2)-.5)*9;A[k]=.04+(u<2?.09:0)+(F(cx+i,y,60,20,92,2)-.5)*.2;MM[k]=AD.indexOf('toprak')}}
 // gövdeli parçalar: taş, kemik, kök. oturt: yüzeyin üstüne z koyar, malzemeyi değiştirir
 const oturt=(x,y,z,m,a)=>{y=Math.round(y);if(y<0||y>=PY)return;const i=ix(Math.round(x),y);if(z>Z2[i]){Z2[i]=z;M2[i]=AD.indexOf(m)+1;A2[i]=a}},Z2=new Float32Array(n).fill(-1e9),M2=new Uint8Array(n),A2=new Float32Array(n);
 {const r=rng(37),T=[];for(let q=0;q<62;q++){const ck=q<40,x=ck?r(PX):r(PX),y=(ck?153+r(-9,10):r()<.5?r(52,84):r(182,226))+dal(x),a=ck?r(4,9)+Math.pow(r(),3)*11:r(7,19);T.push([x,y,a,a*r(.62,.82),q,ck?.0:.02])}
  for(const[x,y,a,b,s,t]of T)for(let j=-b-2;j<=b+2;j++)for(let i=-a-2;i<=a+2;i++){const an=Math.atan2(j/b,i/a),rr=.86+.28*noise(an*1.5+7,s,31),q=Math.hypot(i/a,j/b)/rr;if(q<1){const i0=ix(Math.round(x+i),Math.round(kis(y+j,0,255)));oturt(x+i,y+j,Z[i0]+3+Math.min(1,(1-q*q)*1.5)*b*.62-Math.max(0,i/a*.3-j/b*.35-.1)*3,'tas',t+(hash(s,3,5)-.5)*.13+(noise((x+i)/6,(y+j)/4,s)-.5)*.10)}}}
 const cubuk=(x0,y0,x1,y1,r0,r1,m,z=8,a=0)=>{const dx=x1-x0,dy=y1-y0,L=Math.hypot(dx,dy)||1,rm=Math.max(r0,r1)+1;for(let y=Math.floor(Math.min(y0,y1)-rm);y<=Math.max(y0,y1)+rm;y++)for(let x=Math.floor(Math.min(x0,x1)-rm);x<=Math.max(x0,x1)+rm;x++){const t=kis(((x-x0)*dx+(y-y0)*dy)/(L*L)),d=Math.hypot(x-x0-dx*t,y-y0-dy*t),r=r0+(r1-r0)*t;if(d<=r&&y>=0&&y<PY)oturt(x,y,Z[ix(x,y)]+z+Math.sqrt(Math.max(0,r*r-d*d))*1.25,m,a+(noise(x/5,y/4,9)-.5)*.10)}};
 // kemikler: kaburga dizisi, uzun kemik, omur dizisi. Toprak bir bölümünü örter
 const kaburga=(x,y,n,s,yon)=>{for(let k=0;k<n;k++){let p=[x+k*13*yon,y+k*2.2],a=-1.9*yon-(yon<0?Math.PI:0);const b=30-Math.abs(k-1.6)*3.2;let c=yon>0?-1.0:Math.PI+1.0;for(let i=0;i<b/3;i++){c+=yon*.125;const q=[p[0]+Math.cos(c)*3.4,p[1]+Math.sin(c)*3.4],t=i/(b/3),r=2.5*(1-t*.55);if(noise(i/4,k*3+s,8)>.20)cubuk(...p,...q,r,r*.97,'kemik',5);p=q}}};
 const uzun=(x,y,a,b,r,s)=>{const c=Math.cos(a),d=Math.sin(a),X=x+c*b,Y=y+d*b;cubuk(x,y,X,Y,r,r*.85,'kemik',5);for(const k of[-1,1])cubuk(x-d*r*k*.8,y+c*r*k*.8,x-d*r*k*.9-c*2,y+c*r*k*.9-d*2,r*.98,r*.98,'kemik',6);if(s)for(const k of[-1,1])cubuk(X-d*r*k*.7,Y+c*r*k*.7,X-d*r*k*.8+c*2,Y+c*r*k*.8+d*2,r*1.05,r*1.05,'kemik',6)};
 const omur=(x,y,n,a)=>{for(let k=0;k<n;k++){const X=x+Math.cos(a)*k*11.5,Y=y+Math.sin(a)*k*11.5+k*k*.35;cubuk(X-2.6,Y,X+2.6,Y,4.4-k*.2,4.4-k*.2,'kemik',5);cubuk(X-1,Y-3,X-4.5,Y-10+k*.5,1.7,1.1,'kemik',5)}};
 kaburga(1560,136,5,2,1);uzun(1892,196,.32,38,3.4,0);omur(2180,112,6,.10);uzun(330,116,-.36,32,2.7,0);kaburga(760,190,4,6,-1);uzun(1050,118,.16,40,3.1,0);omur(1270,204,5,-.12);
 // sarkan kökler: üstten iner, incelir, çatallanır; çoğu baş hizasının üstünde biter
 {const r=rng(58);const kok=(x,y,a,b,rr,k)=>{let p=[x,y];const m=Math.ceil(b/5);for(let i=1;i<=m;i++){const t=i/m;a+=(noise(i*.4,k*7+x,3)-.5)*.60+(Math.PI/2-a)*.17;const q=[p[0]+Math.cos(a)*5,p[1]+Math.sin(a)*5];cubuk(...p,...q,Math.max(.7,rr*(1-(i-1)/m)**.75),Math.max(.6,rr*(1-t)**.75),'kok',10,-.02);if(rr>1.2&&r()<.12&&k<2)kok(q[0],q[1],a+(r()<.5?-1:1)*r(.35,.75),b*(1-t)*r(.45,.85),rr*(1-t)*.8+.4,k+1);p=q}};
  let x=20;while(x<PX-10){const iri=r()<.34;kok(x,-6,Math.PI/2+r(-.45,.45),iri?r(74,112):r(26,58),iri?r(3.2,4.8):r(1.3,2.4),0);if(iri&&r()<.7)kok(x+r(6,14),-6,Math.PI/2+r(-.3,.5),r(40,70),r(1.6,2.6),1);x+=r(26,92)}}
 for(let i=0;i<n;i++)if(M2[i]){Z[i]=Z2[i];A[i]=A2[i];MM[i]=M2[i]-1}
 // boyama: eğimden ışık, yakın gölge, ovanın gölgesi, dibe doğru koyulma
 const t=new Tuval(PX,PY),zz=(x,y)=>Z[ix(x,kis(y,0,PY-1))];
 for(let x=0;x<PX;x++){const gs=27+(N(x,7,96,1024,81)-.5)*24+(N(x,8,23,1024,82)-.5)*9;for(let y=0;y<PY;y++){const i=ix(x,y),z=Z[i],m=AD[MM[i]],cis=m=='tas'||m=='kemik'||m=='kok',sx=kis((zz(x+1,y)-zz(x-1,y))*.5,-1.6,1.6),sy=kis((zz(x,y+1)-zz(x,y-1))*.5,-1.6,1.6),nz=1/Math.hypot(sx,sy,1),L=(-sx*.44+sy*.60+.67)*nz;
   let v=.63+(L-.67)*(cis?.62:.50)+A[i];
   let g=0;for(let k=1;k<9;k++)if(zz(x+k,y-k)-z>k*1.9+1.5){g=1;break}if(g)v-=.13;// sağ üstten gelen ışığın yakın gölgesi
   if(zz(x-1,y)-z>4||zz(x,y-1)-z>4||zz(x+1,y)-z>4)v-=.06;
   v-=.15*Math.pow(y/PY,1.15);if(y>240)v-=(y-240)/16*.05;
   const s=(gs-y)/11;v-=.33*kis(s+.5);
   v+=((by(x,y)-.5)*.22+(noise(x/4.4,y/2.9,5)-.5)*.62)*.125;
   /* dövüş hizası: karakterin arkasında desen kısılır */const ds=.42*sm(kis((y-84)/34));v=v*(1-ds)+.045*sm(kis((y-84)/34))+(.565-.15*Math.pow(y/PY,1.15)+((m=='kil'?.03:m=='mil'?-.015:0)))*ds;const P=RAMPA[m],q=kis(Math.floor(v*8),0,7);t.koy(x,y,karis(P[q],R('#3f4f58'),.05+.13*y/PY))}}return t}
// derenin üst kenarındaki dudak: ovanın bittiği yer. Basılan kenardan sönük, düz çizgi değil
function dudak(){const{N,F}=karo(PX,1024),t=new Tuval(PX,40),C=RR(['#26363f','#38464b','#4d5551','#66675a','#827d65','#a0966f']);const y0=x=>6+(N(x,3,58,1024,46)-.5)*6+(N(x,3,11,1024,47)-.5)*2.4;
 for(let x=0;x<PX;x++){const u=y0(x),c=7+15*Math.pow(N(x,8,37,1024,48),1.5)+4*N(x,9,8,1024,49);for(let y=Math.ceil(u);y<u+c&&y<40;y++){const d=y-u;let v=d<1.6?(N(x,5,19,1024,50)>.36?5:4):4.0-d/c*4.2+(F(x,y,17,6,51,2)-.5)*2.6;t.koy(x,y,C[kis(Math.floor(v+(by(x,y)-.5)*.5),0,5)])}}
 const r=rng(8),ot=RR(['#6c6548','#8d7d4b','#b0964f','#cbb064']);let x=4;while(x<PX){const n=2+r(0,5)|0;for(let k=0;k<n;k++){const X=x+k*2.4+r(-1,1),b=r(4,12),e=r(.3,1.1),sark=r()<.55;for(let i=0;i<b;i++){const q=i/b;t.koy(Math.round(X+e*i*(sark?.45:.8)),Math.round(y0(mod(X,PX)|0)+(sark?i*.95:-i*.62+q*q*2)),ot[kis(Math.floor(1+q*2.4+r(0,.8)),0,3)])}}x+=r(16,74)}return t}
// çatlamış kuru çamur. Üstte ışık alan ince yüz (geriye giden eğik çatlaklarıyla), altında incelerek biten yarıklar.
// Kabukların boyu düzensiz, altı kapalı değil: çamur toprağa karışır, kutu gibi durmaz
function camur(koyu){const{N,F}=karo(PX,1024),t=new Tuval(PX,64),r=rng(77),C=RR(['#1b2a36','#2c3b44','#43504f','#5e6358','#7a7562','#97896c','#b3a07b','#ccb98d','#e0d0a0']),UC=R('#f5e8b9'),kc=R('#13212c');
 const yuzH=x=>6.5+(N(x,1,90,1024,3)-.5)*4+(N(x,2,21,1024,4)-.5)*2.4,kal=x=>30+(N(x,3,170,1024,5)-.5)*22+(N(x,4,44,1024,6)-.5)*14+(N(x,5,11,1024,7)-.5)*7;
 const ct=[];let x=6;while(x<PX-16){ct.push({x,b:r()<.35?r(26,46):r(10,24),w:r(1.3,2.7),e:r(-.42,.42),g:r(-13,13),s:ct.length});x+=r()<.22?r(12,22):r(26,88)}
 const D=new Float32Array(PX*64).fill(9),kon=(X,y,g)=>{for(let d=-5;d<=5;d++){const i=y*PX+mod(Math.round(X)+d,PX);if(y>=0&&y<64)D[i]=Math.min(D[i],Math.abs(Math.round(X)+d-X)/g*(d>0?1:1)+(d<0?.001:0))}};
 const yar=(x0,y0,b,w,e,s)=>{for(let k=0;k<b;k++){const q=k/b;kon(x0+e*k+(noise(k/6,s,71)-noise(0,s,71))*4.5,Math.round(y0+k),Math.max(.5,w*(1-q)**1.15))}};
 for(const c of ct){const h=yuzH(c.x);yar(c.x,h,c.b,c.w,c.e,c.s);for(let k=0;k<h;k++)kon(c.x+c.g*(1-k/h),k,k<1.5?.8:1.05);// üst yüzdeki uzantısı: geriye doğru eğilir
  if(c.b>24&&hash(c.s,1,6)<.75){const q=h+c.b*.35;yar(c.x+c.e*c.b*.35+(noise(c.b*.35/6,c.s,71)-noise(0,c.s,71))*4.5,q,c.b*.5,c.w*.6,(hash(c.s,2,6)<.5?-1:1)*(.7+hash(c.s,3,6)*.7),c.s+200)}}
 // kılcal çatlaklar
 for(let i=0;i<70;i++){const x0=r(PX);yar(x0,yuzH(x0)+r(0,5),r(5,15),.6,r(-.7,.7),i+400)}
 // üst yüzde kabukları ayıran yatık çizgiler
 const yatik=[];for(let i=0;i<ct.length;i++)if(hash(i,4,6)<.6){const a=ct[i],b=ct[(i+1)%ct.length],bx=b.x+(i+1==ct.length?PX:0),h=Math.min(yuzH(a.x),yuzH(mod(bx,PX)))*(.42+.2*hash(i,5,6));for(let X=a.x+a.g*(1-h/yuzH(a.x));X<bx+b.g*(1-h/yuzH(mod(bx,PX)));X++){const y=Math.round(h+(noise(X/7,i,8)-.5)*2.6);if(y>2)yatik.push([mod(Math.round(X),PX),y])}}
 for(let x=0;x<PX;x++){const h=yuzH(x),k=kal(x);for(let y=0;y<64;y++){const u=y-h,q=D[y*PX+x];if(y>k&&!(q<1&&y<k+16)){continue}
   if(q<1&&y>1){t.koy(x,y,karis(kc,C[1],kis(y/60)*.5));continue}
   let c;const pr=(noise(x/5.2,y/2.8,8)-.5)*.62+(by(x,y)-.5)*.3;
   if(u<0){let v=.93-(y/h)*.10+(F(x,y,60,9,31,2)-.5)*.22+pr*.10;c=C[kis(Math.floor(v*9),6,8)];if(q<2.1&&D[y*PX+mod(x-1,PX)]<1)c=C[8];if(y>h-1.6&&F(x,1,34,9,35,1)>.42)c=C[6]}
   else{let v=.70-u/k*.50+(F(x,y,46,15,32,3)-.5)*.30+pr*.12+(u<1.5?-.14:0)-(k-y<5?.08:0);const l=D[y*PX+mod(x-1,PX)]<1||D[y*PX+mod(x-2,PX)]<1;if(l)v+=.10;if(D[y*PX+mod(x+1,PX)]<1)v-=.10;if(N(x,y,26,3.2,33)>.80)v-=.13;c=C[kis(Math.floor(v*9),1,7)];if(k-y<7&&kis((k-y)/7)<by(x,y))continue}
   if(y<2)c=UC;else if(y==2&&by(x,1)<.6)c=UC;t.koy(x,y,c)}}
 for(const[x,y]of yatik){const i=(y*PX+x)*4;if(t.d[i+3]&&D[y*PX+x]>=1)t.kar(x,y,C[4],.75)}
 if(koyu){const n=R('#14283a');for(let i=0;i<t.d.length;i+=4)if(t.d[i+3])for(let k=0;k<3;k++)t.d[i+k]+=(n[k]-t.d[i+k])*.52}return t}
const kaydir=t=>{const o=new Tuval(PX,PY);for(let y=0;y<PY;y++)o.d.set(t.d.subarray(y*PX*4,(y+1)*PX*4),((y+UST_SATIR)%PY)*PX*4);return o};
module.exports={duvar,dudak,camur,kaydir,UST_SATIR};
