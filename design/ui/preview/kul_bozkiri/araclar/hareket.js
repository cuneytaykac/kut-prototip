// Açık bozkırın hareketli hâli. Çizimler duraklar.js'ten gelir (değişmez); burada yalnız hareket var.
// node hareket.js h1|h2 <ilk kare> <son kare (hariç)> <klasör> [--durgun]
// Döngü 10,8 sn, 30 kare/sn = 324 kare. Dünya birimi x 4 = ekran pikseli.
const path=require('path'),fs=require('fs');const T=10.8,FPS=30,N=324,PI2=Math.PI*2,GEN=2240,KAMERA=260,PAY=120;
const yukle=w=>{process.env.KUT_GENIS=w;for(const k of Object.keys(require.cache))if(k.startsWith(__dirname)&&k!==__filename)delete require.cache[k];return{D:require('./doga.js'),Q:require('./hacim.js'),Du:require('./duraklar.js'),N:require('./oba.js')}};
// ---- sahneyi bir kez kur: durağan katmanlar + hareket edecek parçaların listesi
function topla(w,hv){const M=yukle(w),{D,Q,Du,N}=M,G={M,ot:[],golge:[],perde:[],ova:[],ufuk:[]};const a={ova:D.ova,golge:D.golge,ser:D.serpinti,perde:D.perde,huzme:Q.huzme,direk:N.direk};G.asil=a;
 class Olc extends D.Kat{constructor(){super();this.a=new Float32Array(Q.W*Q.H)}kars(x,y,c,v){this.a[(y|0)*Q.W+(x|0)]=v}}
 D.tutam=(t,x,y,h,eg,m,s,o)=>G.ot.push({t,k:0,x,y,h,eg,m,s,...o});D.obek=(t,x,y,w,h,eg,m,s,rim,az=1)=>G.ot.push({t,k:1,x,y,w,h,eg,m,s,rim,az});
 D.ova=(t,S,o)=>{a.ova(t,S,o);/* son satır aşağı uzar: zemin dalgalanınca arada boş piksel kalmasın */if(o.y1>D.GY)for(let y=o.y1;y<o.y1+8;y++)t.d.copyWithin(y*Q.W*4,(o.y1-1)*Q.W*4,o.y1*Q.W*4);G.ova.push(t.d.slice());t.d.fill(0)};D.golge=(...q)=>G.golge.push(q);D.kisiler=()=>[];D.ucusan=()=>{};
 D.serpinti=(t,S,u,r,n,o)=>{a.ser(t,S,u,r,n,{...o,x1:1920});if(w>1920)a.ser(t,S,u,Q.rng(77),16,{...o,x0:1936,x1:w-10})};
 // perde kayacağı için soldan PAY kadar fazla hesaplanır (doga.js/perde ile aynı formül)
 D.perde=(t,o)=>{const{x0,x1,y0,y1,eg=.42,s=1}=o,GW=Q.W+PAY,A=new Float32Array(GW*Q.H);for(let y=y0;y<y1;y++)for(let x=-PAY;x<Q.W;x++){const u=x+(y-y0)*eg,q=(u-x0)/(x1-x0);if(q<0||q>1||x<x0-300||x>=x1+300)continue;const f=Q.noise(u/64,y/520,s)*.6+Q.noise(u/23,y/300,s+3)*.4,v=(f-.34)*2.1*Math.sin(q*Math.PI)**.6*Math.min(1,(y-y0)/60)*Math.min(1,(y1-y)/150);if(v>0)A[y*GW+x+PAY]=Math.min(1,v)}G.perde.push({a:A,c:Q.R(o.c),guc:o.guc})};Q.bulut=(t,o)=>{G.ufuk.push(o)};Q.huzme=(t,o)=>{const q=new Olc();a.huzme(q,{...o,guc:1});G.huzme={a:q.a,c:Q.R(o.c),guc:o.guc}};
 N.direk=()=>new Q.Hacim(8,8,4,4);Du.tavanKanca=(t,S,L,m)=>{G.tavan=L;G.tavanM=m;G.S=S};
 G.K=Du.yap(hv,'bozkir');for(const o of G.ot)o.kat=Object.keys(G.K).find(k=>G.K[k]===o.t);return G}
// ---- zaman çizgisi
const sm=t=>t<=0?0:t>=1?1:t*t*(3-2*t),X0=590,DASH0=3.0,DSURE=.16,X1=X0-288,DUR=X1-10,KOS0=3.92,HIZ=520;
const KOSB=KOS0+.084,KX=DUR+16,DON=X0-14,KOSS=KOSB+(DON-KX)/HIZ,BEK=KOSS+.084,FAZ=((T-BEK)*1000)%2804;
function cirak(t){if(t<DASH0)return{x:X0,k:'idle',ms:t*1000+FAZ,ters:0};let u=t-DASH0;if(u<DSURE)return{x:X0+(X1-X0)*(u/DSURE),k:'dash',ms:0,ters:1};u-=DSURE;if(u<.084)return{x:X1+(DUR-X1)*sm(u/.084),k:'run_start',ms:83-u*1000,ters:1};
 if(t<KOS0-.34)return{x:DUR,k:'idle',ms:0,ters:1};if(t<KOS0)return{x:DUR,k:'idle',ms:0,ters:0};if(t<KOSB)return{x:DUR+16*((t-KOS0)/.084)**2,k:'run_start',ms:(t-KOS0)*1000,ters:0};if(t<KOSS)return{x:KX+(t-KOSB)*HIZ,k:'run',ms:(t-KOSB)*1000*130/68,ters:0};if(t<BEK)return{x:DON+14*Math.sqrt((t-KOSS)/.084),k:'run_start',ms:83-(t-KOSS)*1000,ters:0};return{x:X0,k:'idle',ms:(t-BEK)*1000,ters:0}}
const kamera=t=>Math.round(KAMERA*(sm((t-5.5)/2.4)-sm((t-8.1)/2.4)));
const tumsek=(t,c,a,b)=>t<c?sm((t-c+a)/a):sm((c+b-t)/b);const nefes=t=>Math.max(tumsek(t,2.3,1.7,2.2),.85*tumsek(t,7.6,1.8,2.3));
// rüzgâr: sağa, dağa doğru yürüyen sağanak; T'de tam tur
const ruzgar=(x,t)=>{const p=t/T*PI2;return .46*Math.sin(3*p-x/83)*1+.30*Math.sin(5*p-x/49+1.3)+.24*Math.sin(2*p-x/210+.6)};
// çırak geçerken otun yatışı: hızla yatar, yaylanıp doğrulur
const GECIS=[{a:X0+6,b:X1-14,t:DASH0,s:DSURE,g:-1.75},{a:DUR,b:X0,t:KOS0+.06,s:BEK-KOS0-.06,g:.62}];
function itme(x,t){let e=0;for(const p of GECIS){const u=(x-p.a)/(p.b-p.a),d=u<0?-u*Math.abs(p.b-p.a):u>1?(u-1)*Math.abs(p.b-p.a):0;if(d>60)continue;const q=t-(p.t+p.s*Math.max(0,Math.min(1,u)))+.03;if(q<=0||q>3)continue;e+=p.g*Math.exp(-((d/26)**2))*sm(q/.09)*Math.exp(-Math.max(0,q-.12)/.52)*Math.cos(Math.max(0,q-.16)*5.2)}return e}
// ---- çizici
function kur(hv){const dar=topla(1920,hv),otD=dar.ot;const G=topla(GEN,hv),{M,S,K}=G,{Q,D,Du}=M,{R,by,rng,kis,karis,noise}=Q,{Kat,GY,UF}=D,W=Q.W,H=Q.H,gen=1920;
 const u32=d=>new Uint32Array(d.buffer,d.byteOffset,d.byteLength>>2),pak=c=>(255<<24|c[2]<<16|c[1]<<8|c[0])>>>0;
 // ot listesi: 1920 içi onaylı sahnenin aynısı, sağdaki pay geniş çizimden
 const rk=new Map(),renk=m=>{if(!rk.has(m))rk.set(m,m.map(R));return rk.get(m)};// dash yolunun kenarına, dövüş alanının dışına birkaç kısa tutam: tepki görünsün (durağan sahnede yok)
 const yolOt=[];{const r=rng(31);for(let x=318;x<572;x+=r(9,30)){if(noise(x/34,2,7)<.36)continue;yolOt.push({t:null,ek:1,kat:'zemin',k:0,x,y:K.zemin.ustu(x)+3,h:x<500?r(15,27):r(10,17),eg:S.yel*.8,m:S.ot,s:x|0,n:10,rim:S.otUc,kal:2.3,en:.75,az:.32})}}
 const ots=[...otD,...yolOt,...G.ot.filter(o=>o.kat!='on'&&o.x>(o.k?1940:1925))].map(o=>{const m=renk(o.m),rim=o.rim?R(o.rim):null,q={k:o.k,ek:o.ek,kat:o.kat,x:o.x,y:o.y,h:o.h,eg:o.eg,rim};
  const sk=o.x>S.sakin[0]&&o.x<S.sakin[1];q.sal=(o.k?.46:.44)*(sk?.42:1)*(o.kat=='on'?.7:1)*(S.yel/.6);q.sk=sk;{const p=o.kat=='uzak'||o.kat=='orta'?Q.kis((o.y-UF)/(GY-UF)):1;q.wx=(o.x-S.dagX)*(1+1.1*(1-p))+noise(o.x/7,o.y/5,3)*26+o.y*1.7}q.it=o.kat=='on'||o.y<GY-96?0:Math.exp(-Math.max(0,GY-4-o.y)/50);
  if(o.k){const n=m.length;q.w=o.w;q.s=[];for(let i=-o.w;i<=o.w;i++){const u=i/o.w,c=i>>1,hh=o.h*Math.pow(1-u*u,.55)*(.5+.62*Q.hash(c+o.s*31,3,o.s))*o.az,L=[],P=[],es=Q.hash(c,11,o.s);for(let k=0;k<hh;k++){const z=k/hh,v=.12+z*.72+(Q.hash(c,7,o.s)-.5)*.34-(u*Math.sign(o.eg)>0?.08:0);const ri=rim&&z>.8&&Q.hash(c,9,o.s)<.42;L.push(ri?rim:m[kis(Math.floor(v*n),0,n-1)]);P.push(ri||rim&&z>.74&&es<.6?rim:m[kis(Math.floor(v*n)+(z>.34?1:0),0,n-1)])}q.s.push([i,hh,L,P,es])}}
  else{const{n=16,en=.42,kal=3,az=.35}=o,r=rng(o.s),Nn=m.length,L=[];for(let i=0;i<n;i++)L.push([r(-1,1),r(.5,1.05),r(-.32,.32),r()]);L.sort((a,b)=>b[1]-a[1]);Object.assign(q,{en,kal,az,m,Nn,L})}return q});
 const sira={uzak:ots.filter(o=>o.kat=='uzak'),orta:ots.filter(o=>o.kat=='orta'),zemin:ots.filter(o=>o.kat=='zemin'),on:ots.filter(o=>o.kat=='on')};
 // e: rüzgârın eğmesi, it: çırağın itmesi, g: sağanağın gücü (-1..1); sağanak geçerken yaprağın açık yüzü döner, ovada dalga yürür
 function otCiz(F,o,e,dx,yat,it=0,g0=-9,t=0){const h=o.h,ek=o.sk?.42:.12;if(o.k){for(const[i,hh,L0,L1,es]of o.s){const eg=o.eg+e*(.82+.36*es)+it,L=g0>ek+.5*es?L1:L0;for(let k=0;k<L.length;k++){const q=k/hh;F.koy(o.x+dx+i+eg*k*k/h*.9+eg*k*.25,o.y-k*(1-Math.min(.35,Math.abs(eg)*.22)*q)*(1-yat),L[k])}}return}
  o.L.forEach(([u,b,e1,p],i)=>{const eg=o.eg+e*(.62+.76*p)+it+(g0>-9?o.sal*.13*Math.sin(t/T*PI2*(6+Math.floor(p*5))+p*41+o.x):0),hh=h*b*(1-.35*u*u),g=eg*(.55+b*.6)+u*.34+e1,ton=(i/o.L.length)*.45+p*.2+(g0>ek+.5*p?.17:0),KK=Math.ceil(hh*1.2);for(let k=0;k<KK;k++){const q=k/KK,X=o.x+dx+u*h*o.en*.5*(1-q*.1)+g*hh*(q*q*.8+q*.12),Y=o.y-hh*(q-Math.min(.45,Math.abs(g)*.3)*q*q)*(1-yat*q),w=Math.max(1,o.kal*(1-q*.85)),c=o.rim&&p<o.az&&q>.55?o.rim:o.m[kis(Math.floor((ton+q*.42)*o.Nn),0,o.Nn-1)];for(let j=0;j<w;j++)F.koy(X+j-w/2,Y,c)}})}
 const otlar=(F,L,t,kay,dur)=>{for(const o of L){const dx=-kay(o.y);if(o.x+dx<-60||o.x+dx>gen+60)continue;if(dur){if(!o.ek)otCiz(F,o,0,dx,0);continue}const it=o.it?itme(o.x,t)*o.it:0,g=ruzgar(o.wx,t);otCiz(F,o,(.16+.84*g)*o.sal*(1-Math.min(.85,Math.abs(it))),dx,Math.min(.45,Math.abs(it)*.30),it,g,t)}};
 // bulutlar
 const BD=108,UD=36,BT1=5.3,BT2=10.4;/* döngüde kayma: üst bulut 108 px (3 karede 1), ufuk 36 px (9 karede 1); BT1-BT2 arasında kül perdesi başa sarar */const BK=require('./bulut_kay.js')(Q),bl=G.tavan.map(([x,y,w,h,e,s,n],k)=>({x:S.dagX+x,y,e,z:{T,D:BD,F:4.8,tau:5.1+k*.9,yu:.12,kd:3},b:BK.kur({w,h,s,n:n||120,m:G.tavanM,gx:960-x,gy:540-h*.9})}));
 // ufuktaki büyük kümeler: uzak oldukları için üçte bir hızda kayar; dipleri göğe serpme geçişle erir
 const uf=G.ufuk.map((o,k)=>({m:o.m,z:{T,D:UD,F:4.8,tau:4.7+k*1.1,yu:.2,kd:7},b:BK.kur({...o,kb:o.kb||[.1,.26],ufuk:true})}));let ufK=null;
 // bulutun kopyaları (kayarken bir, eşiyle değişirken iki tane) verilen noktalara basılır
 const bulBas=(F,b,m,z,t,dur,yer)=>{for(const{kay,a}of dur?[{kay:0,a:k=>b.G[k]}]:BK.kopya(b,t,z))for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++){const k=j*b.w+i,c=b.b[k];if(!c)continue;const v=a(k);if(v<=0)continue;const[X,Y]=yer(b.OX+i,b.OY+j,kay);if(X<0||X>=gen||Y<0||Y>=H)continue;if(v>=1)F.koy(X,Y,m[c-1]);else F.kars(X,Y,m[c-1],v,z.kd||7)}};
 const bulutCiz=(t,dur)=>{if(!ufK)ufK=new Kat();ufK.d.set(K.gok.d);for(const{m,b,z}of uf)bulBas(ufK,b,m,z,t,dur,(x,y,k)=>[x+k,y]);for(const c of bl)bulBas(ufK,c.b,G.tavanM,c.z,t,dur,(x,y,k)=>[c.x+x-960+k,Math.round(c.y+y-540+c.e*(x-960))]);return ufK};
 const isik=R(hv=='h1'?'#ffe9b4':'#ffdc8c'),ISG=hv=='h1'?.46:.80,gc=[S.dagX,UF-.36*S.dagS],sicak=R(hv=='h1'?'#fff2c8':'#ffd978'),[dE,dK,dG]=hv=='h1'?[.30,2.4,.17]:[.17,2.6,.21];
 const dagD=K.dag.d.slice(),dagP=[];for(let y=UF-S.dagS*1.1|0;y<UF+4;y++)for(let x=S.dagX-S.dagS*.42|0;x<S.dagX+S.dagS*.42;x++){const i=(y*W+x)*4;if(dagD[i+3]<255)continue;const l=(dagD[i]*.3+dagD[i+1]*.59+dagD[i+2]*.11)/255,w=Math.exp(-(((x-S.dagX)/(S.dagS*dG))**2))*kis((l-dE)*dK);if(w>.04)dagP.push([i,w])}
 let gokOn=-1,gok=null;
 function gokCiz(f,dur){const tf=dur?0:f;if(gokOn==tf)return gok;gokOn=tf;const t=tf/FPS,p=tf/N,br=dur?0:nefes((f-f%2)/FPS);
  if(!gok)gok=new Kat();const g=gok;g.d.set(bulutCiz(t,dur).d);
  if(br>0){const rx=S.dagS*.62,ry=S.dagS*.80;for(let y=gc[1]-ry*2.4|0;y<UF+8;y++)for(let x=gc[0]-rx*2.4|0;x<gc[0]+rx*2.4;x++){const a=Math.hypot((x-gc[0])/rx,(y-gc[1])/ry);if(a<2.4)g.kars(x,y,isik,br*ISG*Math.exp(-a*1.7)*(1-a/2.4),12)}}
  if(G.huzme){const z=G.huzme;for(let y=0;y<UF+10;y++)for(let x=0;x<gen;x++){const v=z.a[y*W+x];if(v>0)g.kars(x,y,z.c,v*z.guc*(1+br*.85),10)}}
  G.perde.forEach((z,k)=>{const s0=dur?0:Math.round(BD*p),s1=s0-BD,pw=dur?0:sm((t-BT1)/(BT2-BT1));/* perde bulutla aynı hızda gider */for(let y=0;y<UF+8;y++)for(let x=0;x<gen;x++){const A=z.a[y*(W+PAY)+x-s0+PAY];let v=A;if(pw>0)v=A+(z.a[y*(W+PAY)+x-s1+PAY]-A)*pw;if(v>0)g.kars(x,y,z.c,v*z.guc,7)}});return g}
 const katKoy=(F,d,sx,y0=0,y1=H)=>{const s=u32(d),h=u32(F.d);for(let y=y0;y<y1;y++){const k=typeof sx=='function'?Math.round(sx(y)):sx;for(let x=0;x<gen;x++){const X=x+k;if(X<0||X>=W)continue;const i=y*W+X,v=s[i],a=v>>>24;if(a==255)h[y*W+x]=v;else if(a)F.ort(x,y,[v&255,v>>8&255,v>>16&255],a/255)}}};
 // ova satır satır kayar: ufukta 0,2; orta kattaki eşyanın durduğu yerde 0,5
 const oran=y=>.2+.3*sm((y-704)/96);
 // çırak ve Körmös
 const KH=path.join(__dirname,'kare_hareket/'),KJ=JSON.parse(fs.readFileSync(KH+'kareler.json')),res={};for(const k of['idle','run','run_start','dash'])res[k]=Q.pngOku(KH+'cirak_'+k+'.png');res.kormos=Q.pngOku(KH+'kormos_idle.png');res.goz=Q.pngOku(KH+'kormos_idle_goz.png');
 const tn=R(S.ortam),rc=R(S.kisiUc),onb=new Map();
 function kare(ad,ms,ters){const m=KJ[ad],top=m.ms.reduce((a,b)=>a+b,0);let q=((ms%top)+top)%top,k=0;while(q>=m.ms[k]){q-=m.ms[k];k++}k=m.kare[k];const an=ad+k+'_'+ters;if(onb.has(an))return onb.get(an);const im=res[ad],P=[],al=(x,y)=>x<0||y<0||x>=m.w||y>=m.h?0:im.d[(y*im.w+k*m.w+(ters?m.w-1-x:x))*4+3],ox=ters?m.w-1-m.ox:m.ox;
  for(let y=0;y<m.h;y++)for(let x=0;x<m.w;x++){const s=(y*im.w+k*m.w+(ters?m.w-1-x:x))*4,a=im.d[s+3]/255;if(a<.02)continue;let c=[im.d[s],im.d[s+1],im.d[s+2]];const L=(c[0]*.3+c[1]*.59+c[2]*.11)/255;c=c.map((v,i)=>v*(1-S.ortamG)+S.ortamG*(v*.45+tn[i]*(.10+.64*L)));if(a>.6&&al(x+1,y-1)<90)c=c.map((v,i)=>v+(rc[i]-v)*S.kenarG);else if(a>.6&&al(x+2,y-2)<90)c=c.map((v,i)=>v+(rc[i]-v)*S.kenarG*.38);P.push([x-Math.round(ox),y-Math.round(m.oy),c,a])}
  const r={P,goz:null};if(ad=='kormos'){const g=res.goz,E=[];let sx=0,sy=0,n=0;for(let y=0;y<m.h;y++)for(let x=0;x<m.w;x++){const a=g.d[(y*g.w+k*m.w+x)*4+3];if(a>110){E.push([x-Math.round(ox),y-Math.round(m.oy),R(a>205?'#d6fffa':'#6ff2e6')]);sx+=x-Math.round(ox);sy+=y-Math.round(m.oy);n++}}r.goz={E,x:Math.round(sx/n),y:Math.round(sy/n)}}onb.set(an,r);return r}
 const golgeRenk=R(S.mz[Q.MZ.KUL].g[0]);function golgeKisi(F,x,w){const kx=S.golgeX*w;for(let j=-2;j<9;j++)for(let i=-w-Math.abs(kx);i<w+Math.abs(kx);i++){const q=Math.hypot((i-kx*.5)/(w+Math.abs(kx)*.5),(j-2)/7);if(q<1)F.orts(x+i|0,GY+j,golgeRenk,.8*(1-q*q),4)}}
 const bas=(F,k,x)=>{x=Math.round(x);for(const[a,b,c,q]of k.P)F.ort(x+a,GY+1+b,c,q)};
 // mor sahnede çırak koyu tekerleğin önünde kayboluyordu: yalnız hareketli sürümde tekerlek uzak pusuna yaklaştırılır (durağan resim aynı kalır)
 const TEK=.30,ortaD=K.orta.d.slice();if(hv=='h1'){const pc=R(S.pus);for(let y=700;y<GY+20;y++)for(let x=262;x<488;x++){const i=(y*W+x)*4;if(!ortaD[i+3])continue;for(let j=0;j<3;j++)ortaD[i+j]=Math.round(ortaD[i+j]+(pc[j]-ortaD[i+j])*TEK)}}
 // toz: dash'in kaldırdığı kül
 const tz=S.kulYigin.map(R).concat([R(S.kulUc)]),tp=[tz[2],tz[3],tz[4],karis(tz[4],tz[5],.42),tz[5]],TZ=[];{const r=rng(5);for(let k=0;k<34;k++){const u=k/34+r(-.03,.03);TZ.push({t:DASH0+DSURE*u+.02,x:X0+(X1-X0)*u+14,y:GY-r(1,6),vx:r(-90,-10),vy:r(-150,-26),r0:r(2.5,4.5),r1:r(7,15)*(1-.15*u),o:r(.6,1.25),b:1})}for(let k=0;k<6;k++)TZ.push({t:DASH0+r(0,.05),x:X0+r(-10,16),y:GY-r(0,4),vx:r(-30,60),vy:r(-110,-24),r0:3,r1:r(9,16),o:r(.6,1.1),b:1});
  for(let k=0;k<110;k++){const u=r();TZ.push({t:DASH0+DSURE*u+.02,x:X0+(X1-X0)*u+8,y:GY-r(0,6),vx:r(-150,20),vy:r(-210,-60),o:r(.5,1.35),b:0,c:r()<.5?5:r()<.6?4:3})}for(let k=0;k<5;k++)TZ.push({t:KOSB+k*.105,x:KX+k*.105*HIZ-16,y:GY-1,vx:r(-20,20),vy:r(-26,-10),r0:2,r1:r(4,7),o:.5,b:1})}
 function toz(F,t,c,b){for(const p of TZ){if(p.b!=b)continue;const q=t-p.t;if(q<0||q>p.o)continue;const u=q/p.o,sv=1-Math.exp(-q*4.5),x=p.x+p.vx*sv/4.5+38*q*q*(p.b?1:1.4)-c;let y=p.y+p.vy*sv/2.6*(p.b?1:.62)+(p.b?0:60*q*q);if(y>GY-1)y=GY-1;if(!p.b){F.koy(x,y,tz[p.c]);if(u<.5)F.koy(x+1,y,tz[p.c]);continue}const rr=p.r0+(p.r1-p.r0)*Math.sqrt(u),ye=1.02*Math.pow(u,.9)+.06,sd=(p.t*997+p.x)|0;for(let j=-rr*1.2|0;j<=rr*1.2;j++)for(let i=-rr*1.7|0;i<=rr*1.7;i++){if(y+j>GY)continue;const d=Math.hypot(i/1.45,j)/rr,q=1-d+(noise(i/4.6+sd,j/3.2+u*1.6,3)-.5)*1.5-ye;if(q<=0)continue;F.koy(x+i,y+j,tp[kis(Math.floor(2.3-j/rr*1.6+i/rr*.6+(noise(i/3.4+sd,j/2.6,9)-.5)*1.2),0,j<0&&q<.3?4:3)])}}}
 // kuş sürüsü: soldaki yarın ardından kalkar, dağın ardında kaybolur
 const KUS=[],kr=rng(12);for(let k=0;k<9;k++)KUS.push({d:k?(k+1>>1)*(k%2?1:-1)*r2(kr,9,14):0,g:(k+1>>1)*r2(kr,13,20),f:kr(),h:r2(kr,2.7,3.3),y:r2(kr,-6,6)});function r2(r,a,b){return r(a,b)}
 const kusR=R(hv=='h1'?'#3f2f55':'#33454f'),kusP=karis(kusR,S.pus,.45);
 function kuslar(F,t,c){const a=(t-.9)/6.3;if(a<0||a>1)return;const yol=u=>{const e=u*(1.55-.55*u);return[190+(S.dagX-22-190)*e,602-172*Math.sin(Math.min(1,e*1.02)*Math.PI*.80)+4*e]};for(const b of KUS){const u=a-b.g/1500,s=1.12-.80*sm(a*1.02);if(u<0)continue;const[x,y]=yol(u),X=x-c*.04,Y=y+(b.d*.8+b.y)*s*1.5+Math.sin(t*1.7+b.f*6)*2*s,w=8.5*s,ce=t*b.h+b.f,su=((t*.31+b.f*3)%1)<.30?.18:Math.sin(ce*PI2),col=a<.5?kusR:karis(kusR,kusP,Math.min(1,(a-.5)*2));
   for(let i=-Math.ceil(w);i<=Math.ceil(w);i++){const q=Math.abs(i)/w;if(q>1)continue;const yy=-su*w*.62*Math.pow(q,.85)+(q>.55?(q-.55)*w*.5:0)*(su>0?1:.2);F.koy(X+i,Y+yy,col);if(q<.42&&s>.55)F.koy(X+i,Y+yy+1,col)}if(s>.5){F.koy(X+1,Y+1,col);F.koy(X+2,Y,col)}}}
 // havada süzülen ince kül: her tanenin kendi ömrü var, ömür T'nin tam böleni
 const ZR=S.zerre.map(R),UC=[];{const r=rng(2);for(let k=0;k<400;k++){let x=r(-40,W),y=r(10,GY-10);if(r()<.42){x=S.gx+(r()+r()-1)*620;y=S.gy+(r()+r()-1)*380}if(y<10||y>GY-8)continue;const sk=x>S.sakin[0]-60&&x<S.sakin[1]&&y>640,z=r(),b=sk?1:z>.94?4:z>.76?3:z>.36?2:1,v=[0,26,38,54,74][b]*r(.8,1.25),P=T/(b>2?3:r()<.5?2:1);UC.push({x,y,b,v,P,f:r(),a:r(3,11),fr:Math.floor(r(1,3.99)),d:r(3,9)*(b>2?1.6:1),par:[0,.35,.55,.8,1.1][b],w:r(),c:ZR[kis(Math.floor(r()*ZR.length*(1-.4*Math.exp(-Math.hypot(x-S.gx,y-S.gy)/500))),0,ZR.length-1)]})}}
 function kul(F,t,c){for(const p of UC){const u=((t/p.P+p.f)%1),x=p.x+(u-.5)*p.v*p.P-c*p.par,y=p.y+(u-.5)*p.d*p.P+p.a*Math.sin((u*p.fr+p.w)*PI2);if(x<-4||x>gen||y>GY-3)continue;const e=Math.sin(u*Math.PI),b=Math.min(p.b,e<.22?1:e<.42?2:e<.6?3:4);if(b==1)F.ort(x,y,p.c,p.b==1?Math.round(Math.min(1,e*1.5)*4)/4*.75:.7);else if(b==2){F.koy(x,y,p.c);F.koy(x+1,y,p.c)}else{const don=Math.sin((u*p.P*.8+p.w)*PI2),g=Math.abs(don)<.35?2:b,ko=karis(p.c,S.ovaIs,.35);for(let i=0;i<g+1;i++)for(let j=0;j<b-1;j++)if(!(i==0&&j==0||i==g&&j==b-2))F.koy(x+i,y+j+(don>0?i>>1:-(i>>1)),j==0?p.c:ko)}}}
 const direkOn=new Map();
 function kareCiz(f,dur){const t=f/FPS,c=dur?0:kamera(t),F=new Kat(),kay=k=>Math.round(c*k),br=dur?0:nefes((f-f%2)/FPS);F.d.set(gokCiz(f,dur).d);
  if(!dur)kuslar(F,t,c);
  let dd=K.dag.d;if(br>0){dd=dagD.slice();const z=Math.round(br*16)/16;for(const[i,w]of dagP)for(let k=0;k<3;k++)dd[i+k]+=(sicak[k]-dd[i+k])*w*z*.62}katKoy(F,dd,kay(.05),300,UF+12);
  // uzak
  katKoy(F,G.ova[0],y=>c*oran(y),540,750);otlar(F,sira.uzak,t,y=>kay(oran(y)),dur);katKoy(F,K.uzak.d,kay(.2),560,760);
  katKoy(F,G.ova[1],y=>c*oran(y),746,GY+4);otlar(F,sira.orta,t,y=>kay(oran(y)),dur);
  for(const[tt,b,x,...o]of G.golge)G.asil.golge(F,b,x-kay(.5),...o);katKoy(F,dur?K.orta.d:ortaD,kay(.5),640,GY+20);
  // direk ve keçe: her karede yeniden kurulur, dalga uca doğru yürür. Altında ışık kumaşa yalayarak gelir, eşik aniden döner ve iki renkli şerit gibi durur; bu yüzden orada biraz arkadan verilir
  {const p=t/T*PI2,g=dur?0:ruzgar(190,t);Du.dik(F,{...S,gx:S.gx},G.asil.direk(.98,dur?0:p*9,dur?0:p*12,g),150-c,571,{gol:0,L:[Math.max(-.72,Math.min(.72,(S.gx-150)/420)),S.isikY||.52,dur||hv=='h1'?S.isikZ||-.20:-.18],ay:{ort:dur||hv=='h1'?.22:.32,rim:2,isik:.75}})}
  katKoy(F,K.zemin.d,c,500,H);otlar(F,sira.zemin,t,()=>c,dur);
  if(!dur){toz(F,t,c,1);const a=cirak(t),k=kare(a.k,a.ms,a.ters);golgeKisi(F,Math.round(a.x)-c,a.k=='dash'?44:34);for(const x of S.kisi.slice(1))golgeKisi(F,x-c,56);
   S.kisi.slice(1).forEach((x,i)=>{const z=kare('kormos',t*1000+i*900+300,0);bas(F,z,x-c);const X=x-c+z.goz.x,Y=GY+1+z.goz.y;for(let j=-8;j<=8;j++)for(let q=-12;q<=12;q++){const d=Math.hypot(q/1.4,j);if(d<8)F.orts(X+q,Y+j,R('#35d8ca'),(1-d/8)*.42,4)}for(const[a,b,r]of z.goz.E)F.koy(x-c+a,GY+1+b,r)});bas(F,k,a.x-c);toz(F,t,c,0);kul(F,t,c)}
  otlar(F,sira.on,t,()=>kay(1.15),dur);return F}
 return{kareCiz,W,H,Q,ots}}
if(require.main===module){const ar=process.argv.slice(2),dur=ar.includes('--durgun'),[hv,a,b,kl]=ar.filter(q=>q!='--durgun'),z=Date.now(),C=kur(hv);console.log(hv,'kurulum',Date.now()-z,'ms, ot',C.ots.length);fs.mkdirSync(kl,{recursive:true});const o=Buffer.alloc(1920*1080*4);let z1=Date.now();const LS=String(a).includes(',')?a.split(',').map(Number):Array.from({length:b-a},(_,i)=>+a+i);for(const f of LS){const F=C.kareCiz(f,dur);for(let y=0;y<1080;y++)Buffer.from(F.d.buffer,y*C.W*4,1920*4).copy(o,y*1920*4);C.Q.pngYaz(path.join(kl,(dur?'durgun':'k_'+String(f).padStart(4,'0'))+'.png'),1920,1080,o)}console.log(hv,a,b,'kare başına',Math.round((Date.now()-z1)/LS.length),'ms')}
module.exports={kur,N,T,FPS,cirak,kamera,nefes};
