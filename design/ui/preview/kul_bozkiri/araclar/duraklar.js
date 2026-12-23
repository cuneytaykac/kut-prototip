// node duraklar.js [h1_bozkir h1_oba h2_bozkir h2_oba] [--cikti klasör] : iki durak x iki hava. Katmanlar ayrı yazılır.
const D=require('./doga.js'),Q=require('./hacim.js'),HV=require('./hava.js'),{dag}=require('./dag.js'),N=require('./oba.js'),path=require('path'),fs=require('fs');
const{noise,fbm,rng,kis,dalga,R,W,H,boya,MZ:M,karis,rampa,mal,puslaM}=Q,{GY,UF,Kat}=D;
// ---------------------------------------------------------------- hava ayarları
const AYAR={
 h1:{mz:HV.H1.mz,pus:'#c98a86',pusG:.80,bosluk:'#0c0a1a',yel:.55,ortam:'#b893c4',ortamG:.30,kenarG:.8,kisiUc:'#ffd9a4',golgeC:'#2b2246',golgeX:.2,golgeKy:.5,zerre:['#fff0c4','#ffd08e','#f3a878','#d98a86'],ovaIs:'#352a4e',
  ovaOt:['#4d3b5e','#674c69','#855e70','#a87672','#cf9676','#efba85'],ovaKul:['#4e3f54','#64505f','#7d646b','#987a75','#b8927f'],ot:['#3a2c50','#543d60','#775468','#a2706c','#d09672'],otUc:'#ffd095',kulYigin:['#3a2f4c','#524257','#6b5662','#866b6e','#a8857a'],kulUc:'#ecba90',on:['#130f24','#1c1631','#2a203f','#3d2d4e'],onUc:'#a86e6c',dolgu:[-.45,.65,.5],yerIsik:1.05},
 h2:{mz:HV.H2.mz,pus:'#dcc48a',pusG:.68,bosluk:'#070f1a',yel:.7,ortam:'#e2cf9c',ortamG:.2,kenarG:.72,kisiUc:'#fbe9b0',golgeC:'#22374b',golgeX:.3,golgeKy:.42,zerre:['#fff3c4','#f0d692','#d6b876','#a9a37e'],ovaIs:'#2b3f4b',
  ovaOt:['#4d5b50','#7c6f3f','#aa8739','#d0a041','#e8ba52','#f8d780'],ovaKul:['#465660','#5d6a6a','#787d75','#97947d','#baa985'],ot:['#33464a','#665f36','#a07e34','#d19d3e','#efc058'],otUc:'#ffe79a',kulYigin:['#2c4253','#435663','#5f6c6b','#827f6b','#a89a70'],kulUc:'#e8d292',on:['#0a1622','#112433','#1d3644','#2f4a4e'],onUc:'#c09a48',dolgu:[-.3,.8,.45],isikZ:.10,isikY:.62,yerIsik:.95}};
// ---------------------------------------------------------------- durakların yeri
const DURAK={
 // yukarıdan inersin, önün boydan boya açık: sol yar -> düzlük -> çukur -> alçak kaya
 bozkir:{dagX:1226,dagS:212,parca:[[-60,236,568],[-60,1262,GY],[1450,W+60,GY],[1520,1812,692,{ag:.05}]],cuk:[1262,1450],kisi:[590,900,1118],sakin:[500,1210]},
 // sol yanı ocak, sağa doğru tırmanır: düzlük -> çukur -> çadır iskeleti -> yar
 oba:{dagX:968,dagS:248,parca:[[-60,1192,GY],[1378,W+60,GY],[1752,W+60,568]],cuk:[1192,1378],kisi:[640,900,1092],sakin:[600,1170]}};
// nesne dik: boya, gölge düşür, dibini göm
function dik(t,S,Hn,x,y,{pus=0,gom=0,gomG=null,gol=.5,rim=2,L=null,cevir=false,ay={}}={}){const l=L||[Math.max(-.72,Math.min(.72,(S.gx-x)/420)),S.isikY||.52,S.isikZ||-.20];const b=boya(Hn,{L:cevir?[-l[0],l[1],l[2]]:l,mlz:pus?puslaM(S.mz,S.pus,pus):S.mz,rim,yuz:1,gur:.35,dg:.55,ort:S.isikZ?.38:.33,golge:110,dolgu:S.dolgu,tx:x-Hn.ox|0,ty:y-Hn.oy|0,...ay});
 for(let j=Math.max(0,b.oy+(gom?1:3)|0);j<b.h;j++)for(let i=0;i<b.w;i++)b.d[(j*b.w+i)*4+3]=0;
 if(gol){const kx=Math.max(-1.3,Math.min(1.3,(x-S.gx)/520));D.golge(t,b,x,y,kx,S.golgeKy*(.35+.65*(y-UF)/(GY-UF)),S.golgeC,gol,cevir)}t.res(b,x,y,cevir);if(gom)D.yigin(t,x+(gomG?gomG[1]:0),y+2,gomG?gomG[0]:b.w*.36,gom,S,x|0);return b}
function dagKoy(t,S,Hv){const s=S.dagS,m=dag(s);const mz=Hv=='h1'?{[M.DEMIR]:Q.mlz(['#231c3d','#2e254b','#3d3159','#4f3f68','#654d74'],['#74506f','#a5646d','#df956f','#ffd392'],'#ffd896'),[M.SUS]:Q.mlz(['#8a4c5c','#c47460','#ee9f68'],['#ffbe74','#ffd890','#fff0bc'],'#fff4cc'),[M.IS]:Q.mlz(['#281f42','#382c52','#4c3c62','#664d70'],['#965c62','#d88966','#ffc07c','#ffe6aa'],'#ffe2a2')}
  :{[M.DEMIR]:Q.mlz(['#101f2c','#172b3a','#21394a','#2f4a59','#415c66'],['#4b6060','#7a7757','#ae985a','#e2c983'],'#f8e4a4'),[M.SUS]:Q.mlz(['#57644f','#8c8456','#bfa662'],['#d6bd74','#eed691','#fbedb8'],'#fdf2c4'),[M.IS]:Q.mlz(['#182b30','#254042','#38534f','#51695c'],['#6b7052','#a08f58','#d8bd70','#f8e4a2'],'#fbecb4')};
 const L=[.04,.5,-.55];const b=boya(m,{L,mlz:mz,rim:1,rimEsik:s*.05,gur:.3,golge:120,ort:.34,dg:.62,dolgu:[-.55,.45,.35],lamba:[{x:m.ic.orta[0],y:m.ic.orta[1],z:.13*s,r:.24*s,g:Hv=='h1'?1.35:1.05},{x:m.ic.ust[0],y:m.ic.ust[1],z:.1*s,r:.18*s,g:1.2}],aoR:[2,s*.03,s*.07],tx:S.dagX-m.ox|0});
 t.res(b,S.dagX,UF+4);const ps=R(S.pus);// dibi pusa karışır
 for(let y=UF-s*.55|0;y<UF+8;y++)for(let x=S.dagX-s*1.3|0;x<S.dagX+s*1.3;x++)t.kars(x,y,ps,Math.pow(kis((y-(UF-s*.5))/(s*.5)),1.5)*(Hv=='h1'?.62:.52)+(Hv=='h1'?.05:.03),8)}
// ---------------------------------------------------------------- gök
// yüksek kümeler: ufuktakilerle aynı dilde, dağa doğru eğilen uzun bulutlar; dağa bakan yüzü ışıklı, altı şerit şerit erir
function tavan(t,S,L,m){if(module.exports.tavanKanca)return module.exports.tavanKanca(t,S,L,m);for(const[x,y,w,h,e,s,n]of L){const g=new Q.T(),cx=S.dagX+x;Q.bulut(g,{x:960,y:540,w,h,s,m,gx:960-x,gy:540-h*.9,n:n||120,erit:.62,kb:[.11,.27]});for(let j=0;j<H;j++)for(let i=0;i<W;i++){const q=(j*W+i)*4;if(g.d[q+3])t.kar(cx+i-960,Math.round(y+j-540+e*(i-960)),[g.d[q],g.d[q+1],g.d[q+2]],1)}}}
function gokH1(t,S){Q.gok(t,[[0,'#2d2852'],[170,'#40346a'],[320,'#5f4377'],[450,'#8c567d'],[550,'#bd7179'],[630,'#e4987a'],[UF,'#f6bd86']],{ufuk:UF,s:3,gx:S.gx,gy:S.gy,isik:'#ffe3a6',yay:[250,190],guc:.98,n:32,oyna:22});
 const mb=mal(['#4a386b','#6a4878','#94597c','#c4757a','#ec9f7c','#ffcf94'],'#ffeab8');
 Q.bulut(t,{x:S.dagX+520,y:UF-14,w:900,h:190,s:21,m:mb,gx:S.gx,gy:S.gy-30,n:120,erit:.42});Q.bulut(t,{x:S.dagX-560,y:UF-8,w:980,h:150,s:27,m:mb,gx:S.gx,gy:S.gy-20,n:110,erit:.42});
 const mt=mal(['#231e42','#2b254d','#372d5b','#4a3b6b','#674878','#97607c','#d98c7b'],'#fcc48e'),oba=S.bs==17;
 tavan(t,S,oba?[[-580,282,1560,270,.05,21,150],[800,262,1300,250,-.05,63,150]]:[[-800,318,1500,280,.05,21,150],[610,238,1100,190,-.06,69,140]],mt);
 Q.huzme(t,{gx:S.gx,gy:S.gy,c:'#f4a98a',guc:.32,s:S.bs+3,r0:80,r1:640,sik:6})}
function gokH2(t,S){Q.gok(t,[[0,'#4c6377'],[170,'#69808a'],[320,'#96997f'],[455,'#bda876'],[570,'#d8bb7c'],[UF,'#ead090']],{ufuk:UF,s:5,gx:S.gx,gy:S.gy,isik:'#f6e2a6',yay:[300,230],guc:.72,n:32,oyna:26});
 // donuk güneş
 const r=Math.round(S.dagS*.265);for(let j=-r-14;j<=r+14;j++)for(let i=-r-14;i<=r+14;i++){const d=Math.hypot(i,j)+(noise(i/8,j/8,3)-.5)*1.6;if(d<r)t.koy(S.gx+i,S.gy+j,R(d>r-3?'#fbeebb':j+i*.4>18+(Q.by(i+99,j+99)-.5)*10?'#f0dc9e':'#f7e8b2'));else if(d<r+12)t.kars(S.gx+i,S.gy+j,R('#f6e2a6'),(1-(d-r)/12)*.6,4)}
 const mb=mal(['#657c84','#80908a','#a3a180','#cbb47c','#e9cf8e','#f9e8b0'],'#fdf2c6');
 Q.bulut(t,{x:S.dagX+470,y:UF-10,w:1000,h:170,s:41,m:mb,gx:S.gx,gy:S.gy,n:120,erit:.45});Q.bulut(t,{x:S.dagX-640,y:UF-6,w:760,h:110,s:47,m:mb,gx:S.gx,gy:S.gy,n:90,erit:.45});
 const mt=mal(['#2f4356','#394e60','#465b6a','#5a6e76','#79837c','#a59d7b','#d3bd82'],'#efdaa0'),oba=S.bs==17;
 tavan(t,S,oba?[[-640,276,1560,260,.05,81,150],[760,284,1300,260,-.05,83,150]]:[[-840,296,1500,270,.05,91,150],[560,232,1180,210,-.06,41,140]],mt);
 D.perde(t,{c:'#566e78',x0:S.dagX+120,x1:S.dagX+760,y0:120,y1:UF+6,guc:.5,eg:.34,s:5});D.perde(t,{c:'#647a7e',x0:S.gx-460,x1:S.gx-40,y0:60,y1:UF-10,guc:.44,eg:.36,s:9});D.perde(t,{c:'#5c7480',x0:-160,x1:300,y0:90,y1:UF,guc:.42,eg:.3,s:13})}
// ---------------------------------------------------------------- kurulum
function yap(hv,dr){const S={...AYAR[hv],...DURAK[dr]};S.gx=S.dagX+(hv=='h1'?0:Math.round(.02*S.dagS));S.gy=hv=='h1'?UF-S.dagS*.36:Math.round(UF-S.dagS*.80);S.bs=dr=='oba'?17:11;S.bt={h1bozkir:135,h1oba:107,h2bozkir:170,h2oba:135}[hv+dr];S.yon=0;S.Lyer=[dr=='oba'?-.42:.42,.72,hv=='h1'?-.10:.12];
 S.ovaIsik=hv=='h1'?(x,p)=>.46*Math.exp(-Math.abs(x-S.gx)/(130+620*p))*(1-p*.55)-.10-.10*p:(x,p)=>.30*Math.exp(-Math.abs(x-S.gx)/(230+560*p))*(1-p*.5)+.02-.10*p-(fbm(x/420+3,p*5,71,2)>.57?.22:0);
 const K={gok:new Kat(),dag:new Kat(),uzak:new Kat(),orta:new Kat(),zemin:new Kat(),on:new Kat()};
 (hv=='h1'?gokH1:gokH2)(K.gok,S);dagKoy(K.dag,S,hv);
 // uzak: iki sıra alçak tepe ve ovanın uzak yarısı
 const t1=hv=='h1'?[['#9a6579','#b67a7a','#d6957b'],'#ffd298',['#6d4c6c','#875b70','#a87074'],'#f7bb86']:[['#9b9d86','#b6ab7e','#d0bc80'],'#f3e0a4',['#687f84','#878c78','#ad9e6e'],'#ecd592'];
 const kg=(c,r,h,x)=>{const q=(x-c)/r;return Math.abs(q)>=1?0:h*Math.pow(Math.cos(q*1.5708),1.4)},yn=0,ax=S.dagX;
 D.tepe(K.uzak,{f:x=>9+dalga(x,3,420,9,130,4)+kg(ax-560,420,40,x)+kg(ax+620,460,46,x),m:t1[0],rim:t1[1],gx:S.gx,yon:yn,pus:S.pus,pg:.7,s:2,dip:UF+8});
 D.tepe(K.uzak,{f:x=>5+dalga(x,5,300,7,90,3)+kg(ax-330,260,20,x)+kg(ax+420,300,30,x)+kg(ax-900,380,44,x),m:t1[2],rim:t1[3],gx:S.gx,yon:yn,pus:S.pus,pg:.62,s:4,dip:UF+12});
 const hedef=dr=='oba'?770:760,iz=p=>[ax+(hedef-ax)*Math.pow(p,1.25)+Math.sin(p*7)*16*p,3+p*46,.8+p*6];
 D.ova(K.uzak,S,{y0:UF+8,y1:748,iz,sakin:S.sakin,s:dr=='oba'?5:1,kul:dr=='oba'?.485:.515});D.ova(K.orta,S,{y0:748,y1:GY+2,iz,sakin:S.sakin,s:dr=='oba'?5:1,kul:dr=='oba'?.485:.515});
 (dr=='oba'?oba:bozkir)(K,S,hv);
 // zemin
 const Y=D.yer(S,S);D.cukur(K.zemin,S,...S.cuk);K.zemin.res(Y.b,0,Y.b.oy+Y.y0);K.zemin.ustu=x=>{let u=9999;S.parca.forEach(([a,b],i)=>{if(x>=a&&x<=b)u=Math.min(u,Y.ust[i](x))});return u};
 (dr=='oba'?obaZemin:bozkirZemin)(K,S,hv);const r=rng(9),t=K.zemin,mt=S.ot;
 D.serpinti(t,S,x=>GY+dalga(x,40+S.parca.findIndex(q=>q[2]==GY&&x>=q[0]&&x<=q[1])*7,110,2.4,17,1.1),r,90,{atla:[S.cuk]});
 // üst kenardaki otlar: düzlükte kısa, kenarda gür
 for(let x=4;x<W;x+=r(12,44)){if(x>S.cuk[0]-10&&x<S.cuk[1]+10)continue;const y=K.zemin.ustu(x),sk=x>S.sakin[0]&&x<S.sakin[1]&&y>800;if(noise(x/90,1,88)<(sk?.52:.34))continue;D.tutam(t,x,y+3,sk?r(7,14):r(16,34),S.yel*.8,mt,x|0,{n:sk?7:13,rim:S.otUc,kal:sk?2:2.6,en:.7,az:.3})}
 for(const[a,b,y]of S.parca)for(const[x,yn]of[[a,-1],[b,1]]){if(x<0||x>W)continue;for(let i=0;i<4;i++)D.tutam(t,x-yn*(4+i*17),y+4,r(22,42)*(y<GY?1.05:.85),S.yel*.7+yn*.12,mt,x+i|0,{n:15,rim:S.otUc,kal:2.8,az:.34})}
 // ön: karakterler, kül, alt köşelerde koyu ot
 K.goz=D.kisiler(K.on,S,S.kisi);D.ucusan(K.on,S,dr=='oba'?4:2,330);
 for(const[a,b,h]of[[-30,300,104],[1600,1960,112]])for(let x=a;x<b;x+=r(15,34)){const q=Math.min(1,Math.min(x-a+50,b-x+50)/150);D.tutam(K.on,x,1096,h*q*r(.6,1.15),S.yel*.7,S.on,x|0,{n:13,rim:S.onUc,kal:4.4,en:.5,az:.14})}
 return K}
// ---------------------------------------------------------------- durak 1
function bozkir(K,S){const o=K.orta,u=K.uzak;
 dik(u,S,N.balbal(.24,{eg:-.1}),820,706,{pus:.55,rim:1,gol:0});dik(u,S,N.balbal(.20,{eg:.08}),842,704,{pus:.58,rim:1,gol:0});
 dik(o,S,N.gomulu(1.0),372,846,{gom:26,gomG:[96,0],gol:.5})}
function bozkirZemin(K,S){const t=K.zemin;dik(t,S,N.direk(.98),150,571,{gol:0,ay:{ort:.22,rim:2,isik:.75}});D.yigin(t,152,572,34,11,S,3);dik(t,S,N.balbal(1.0,{eg:.17}),1672,700,{gol:0});D.yigin(t,1668,696,70,15,S,5)}
// ---------------------------------------------------------------- durak 2
function oba(K,S){const u=K.uzak,o=K.orta;
 dik(u,S,N.cadir(.24,{s:8,kece:.6}),742,716,{pus:.50,rim:1,gol:.3});dik(u,S,N.cadir(.20,{s:4,yon:-1,kece:.5}),1130,712,{pus:.55,rim:1,gol:.3});dik(u,S,N.cit(.36,{s:4,n:8}),800,730,{pus:.44,rim:1,gol:0});
 dik(o,S,N.cadir(.76,{s:3,yon:1}),1268,802,{pus:.16,gom:20,gomG:[186,0],gol:.5});dik(o,S,N.cit(.62,{s:2,n:4}),1530,790,{pus:.14,gol:.3});
 dik(o,S,N.ocak(1.04),330,846,{gom:15,gomG:[190,-20],gol:.45});dik(o,S,N.ors(1.0),552,851,{gol:.45});D.yigin(o,552,853,52,9,S,4);
 dik(o,S,N.kazan(.80),1322,846,{gol:.3,pus:.04,gom:8,gomG:[44,2]});dik(o,S,N.atesHalka(.72),768,840,{gol:.25,pus:.06})}
function obaZemin(K,S){const t=K.zemin;
 dik(t,S,N.cadir(.80,{tur:'iskelet',s:5,duvarB:166,egim:.07}),1572,GY+4,{gol:0,gom:14,gomG:[176,0]});
 dik(t,S,N.kagni(.74),1846,577,{gol:0,cevir:true});D.yigin(t,1866,573,60,9,S,8)}
module.exports={yap,dik};
if(require.main===module){const ar=process.argv.slice(2),ci=ar.indexOf('--cikti'),cik=ci>=0?ar.splice(ci,2)[1]:path.join(__dirname,'..'),L=ar.length?ar:['h1_bozkir','h1_oba','h2_bozkir','h2_oba'];
 for(const ad of L){const z=Date.now(),K=yap(...ad.split('_')),t=new Kat(),kd=path.join(cik,'katmanlar_durak');fs.mkdirSync(kd,{recursive:true});let i=1;for(const k of['gok','dag','uzak','orta','zemin','on']){t.ustune(K[k]);Q.pngYaz(path.join(kd,`${ad}_${i++}_${k=='on'?'karakter_on':k}.png`),W,H,K[k].d)}Q.pngYaz(path.join(cik,ad+'.png'),W,H,t.d);console.log(ad,Date.now()-z,'ms')}}
