// node sahneler.js 1234 [klasör] : dört renk ve ışık. Oda aynı; ışığın yönü, güneş, bulut ve ocakların dizilişi değişir.
const X=require('./renk.js'),O=require('./oda.js'),N=require('./nesne.js'),path=require('path');const{mal,pusla,rng,noise,fbm,dalga,kis,R,W,H,by}=X;const{GY,sira,tepe,kurgan,golge}=O;
// nesneyi ışığa göre kenarla, gölgesini düşür, dibini külle göm
function dik(t,S,o,x,tb,{m,w=2,g=.55,gom=1,gol=1,mk}={}){const lx=S.gx-x,ly=Math.min(-40,S.gy-(tb-o.h*.6));X.isikKenar(o,lx,ly,{w,koyu:2,ek:w>1?2:0});if(gol&&g)golge(t,o,x-o.w/2|0,tb,S.golgeC,{kx:S.gkx!==undefined?S.gkx:-(lx/900),ky:(S.gky||.42)*(.22+.78*kis((tb-715)/115)),guc:g});t.iz=2;t.bas(o,x-o.w/2,tb-o.h,m);t.iz=1;
 if(gom){const G=o.w*.56,mm=mk||S.m.kulu;for(let i=-G;i<G;i++){const q=(1-(i/G)**2),h=q*Math.min(20,o.h*.09)*(.5+noise((x+i)/38,1,4))*gom;for(let j=-3*q;j<h;j++){const d=h-j;d<1.6?t.koy(x+i,tb-j,mm[14]):t.ton(x+i,tb-j,.72-(d/h)*.3-S.L[0]*-(i/G)*.18,mm,6,.5)}}}}
const S={};
// ---------------------------------------------------------------- R1 mor alacakaranlık: güneş ufukta, ışık arkadan
S[1]={L:[.25,-.5,.35],gx:884,gy:664,yel:.5,tohum:5,yildiz:1,golgeC:'#5a3f8f',golgeX:.2,gky:.75,ortam:'#c4a3e6',ortamG:.3,kenarG:.75,kisi:[0,-1],zerre:['#ffe6b8','#ffc79a','#ffd9e6'],isR:'#7d5fae',cukur:['#2a1f5a','#a67bb5'],basak:.25,
 ciz(t){const s=this,uf=690;const P='#f7b7a4';
  s.m={kul:mal(['#4a357f','#6c4c98','#9468ac','#bf88b8','#e3adb8','#fdd0bd'],'#fff0cf'),kulu:mal(['#8e70b8','#b391c8','#d6b0ca','#f3cfc6'],'#ffe9cd'),yar:mal(['#35296b','#4f3984','#735099','#a06ba6','#cd8aaa','#f2aea6'],'#ffdcae'),kesit:mal(['#1d1748','#2b205c','#40306f','#5e4487','#855c98','#ad76a2'],'#e6a2a8'),ot:mal(['#3a2b72','#5e4390','#8c5fa2','#c07fa8','#eda6a2'],'#ffe0ae'),on:mal(['#221a52','#332563','#4b3478'],'#c07fa8'),komur:mal(['#1a1440','#2b2158','#453374'],'#d08fae')};
  X.gok(t,[[0,'#51479f'],[150,'#6f53ae'],[300,'#a067b8'],[430,'#d680b0'],[540,'#f4a49b'],[630,'#ffc98f'],[uf,'#ffe7ae']],{ufuk:uf,s:3,gx:s.gx,gy:s.gy,isik:'#fff0bd',yay:[330,170],guc:.95,n:30});
  const mb=mal(['#57489c','#7452a6','#9c62b0','#cc78ae','#f39c9c','#ffc79c','#ffe6b6'],'#fff2c4');
  for(const[x,y,w,h,a]of[[330,96,1100,34,11],[1480,60,900,30,12],[980,190,760,26,13],[1690,236,760,34,14],[120,280,620,28,15],[1230,330,560,16,16],[520,392,520,15,17]])X.serit(t,{x,y,w,h,s:a,m:mb});
  X.huzme(t,{gx:s.gx,gy:s.gy,c:'#ffd9a6',guc:.34,s:4,r0:90,r1:1000,sik:7});
  const mc=mal(['#6a4fa4','#8a5cb0','#b06cb4','#dd86ac','#fbac98','#ffd3a0','#ffeebd'],'#fff6cf');
  X.bulut(t,{x:1560,y:610,w:900,h:250,s:21,m:mc,gx:s.gx,gy:s.gy,n:120});X.bulut(t,{x:140,y:640,w:760,h:180,s:27,m:mc,gx:s.gx,gy:s.gy,n:90});
  X.diskk(t,s.gx,s.gy,60,['#fff2b8','#fffbe0'].map(R));
  const h1=mal(['#a878bd','#c288bb','#dd9cb4','#f3b6a8'],'#ffdcab'),h2=mal(['#7c5aa8','#9a68b0','#bd7fb4','#dc9bb0'],'#ffd0a4');
  tepe(t,{f:x=>26+dalga(x,3,420,18,130,6),taban:uf+4,m:h1,lx:0,pus:P,s:2});tepe(t,{f:x=>Math.max(kurgan(300,300,92,5)(x),kurgan(1190,190,64,6)(x),kurgan(1430,260,88,7)(x),10+dalga(x,5,300,8)),taban:uf+10,m:h2,lx:0,pus:P,s:4});
  const L=[.35,-.6,.4];const m2=pusla(mal(['#3b2b70','#5c3f8a','#86569b','#b973a4'],'#ffc79a','#2c2059'),'#d893b4',.34),m3=mal(['#2d2260','#48337e','#6c4796','#985fa2','#c97fa4','#f3a596'],'#ffd9a2','#1d1648');
  const om=mal(['#5b4290','#7f56a4','#a870b2','#d18fb6'],'#ffe0b4');
  sira(t,{isR:s.isR,y:uf+6,s:11,m:mal(['#c48fc0','#dea4b8','#f3bda9','#ffd6a8'],'#ffe9b9'),om:pusla(om,P,.55),boy:6,ton:[.95,.4],der:30});
  dik(t,s,N.balbal(96,11,L),1150,722,{m:m2,w:1,g:.4});dik(t,s,N.balbal(74,12,L,{eg:.12,kafa:.66}),1218,716,{m:m2,w:1,g:.4});dik(t,s,N.ocak(84,4,L),664,728,{m:m2,w:1,g:.4});
  sira(t,{isR:s.isR,y:730,s:12,m:mal(['#b286c2','#cc9ac2','#e3b1ba','#f8cdb4'],'#ffe3bd'),om:pusla(om,P,.35),boy:10,ton:[.9,.42],der:44,kul:mal(['#b98dc2','#d0a3c4','#e6b9c0','#f7cfbf'],'#ffe6c8'),yel:.6});
  dik(t,s,N.cadir(112,4,[.3,-.5,.4],{eksik:.22,kece:.32}),470,784,{m:pusla(m3,'#d893b4',.22),w:2,g:.5});
  sira(t,{isR:s.isR,y:782,s:13,m:mal(['#a07cc0','#bb93c8','#d3acc8','#ebc7c4'],'#ffe3c4'),om:pusla(om,P,.15),boy:15,ton:[.86,.45],der:60,kul:mal(['#a684c4','#c09cc8','#d8b3ca','#ecc8ca'],'#ffe4cf'),yel:.6});
  dik(t,s,N.ocak(212,3,L,{yan:-1,yik:.5}),790,836,{m:m3,w:3});dik(t,s,N.ocak(176,9,L,{yik:.8}),1512,836,{m:m3,w:2});dik(t,s,N.ors(46,L),1128,826,{m:m3,w:2,g:.4});
  sira(t,{isR:s.isR,y:838,s:14,m:mal(['#8e70b8','#aa88c4','#c4a2c8','#dcbccb'],'#ffe3c8'),om,boy:18,ton:[.85,.5],der:50,kul:mal(['#9679be','#b393c8','#ccaacb','#e2c0ca'],'#ffe2d0'),yel:.6});
}};
// ---------------------------------------------------------------- R2 altın bozkır: güneş sol üstte, hâleli
S[2]={L:[-.62,-.52,.45],gx:330,gy:214,yel:.75,tohum:6,golgeC:'#5f86a4',golgeX:1.3,gkx:.95,gky:.3,ortam:'#f2dfae',ortamG:.2,kenarG:.6,kisi:[-1,-1],zerre:['#fffbe0','#ffe9a0','#ffffff'],isR:'#8b8f86',cukur:['#1a3852','#a9c2a0'],basak:.8,
 ciz(t){const s=this,uf=690,P='#f3ebb9';
  s.m={kul:mal(['#4b6c80','#7a8f8a','#ada984','#d9c68c','#f5e2a6'],'#fffbd8'),kulu:mal(['#98a98e','#c6bf8c','#ead89c','#fbecb8'],'#fffbd8'),yar:mal(['#2f5069','#48708a','#74938f','#b0ac86','#e2ca8c','#fdeab0'],'#fffbd8'),kesit:mal(['#152c44','#1f3f58','#31576b','#507479','#7f927f','#b4ad82'],'#ecd595'),ot:mal(['#5d6a48','#94803a','#d09f38','#f3c556','#ffe48c'],'#fffac4'),on:mal(['#1c3a4c','#34523f','#6d6a34'],'#e9bd55'),komur:mal(['#1a2a3c','#2e4356','#4d6472'],'#e2d49c')};
  X.gok(t,[[0,'#7fb4b2'],[170,'#9cc6b6'],[330,'#bdd7ba'],[480,'#dbe3b9'],[600,'#f3ebb8'],[uf,'#fff3c4']],{ufuk:uf,s:5,gx:s.gx,gy:s.gy,isik:'#fff6c8',yay:[300,260],guc:.8,n:30});
  // hâle ve yalancı güneşler
  for(let y=0;y<640;y++)for(let x=0;x<900;x++){const dx=x-s.gx,dy=y-s.gy,d=Math.hypot(dx,dy),a=Math.atan2(dy,dx),h=1-Math.abs(d-262)/(d<262?12:26);if(h>0){const g=.16+.5*Math.pow(Math.abs(Math.cos(a)),1.5)+.2*Math.pow(Math.max(0,-Math.sin(a)),3);t.kars(x,y,R(d<262?'#ffe9b4':'#fffbe2'),h*g*(.55+.8*noise(Math.cos(a)*3+9,Math.sin(a)*3+9,71)),6)}const ux=Math.abs(dx)-262,q=Math.hypot(ux<0?ux/15:ux/64,dy/(ux<0?26:26-Math.min(18,ux*.3)));if(q<1)t.kars(x,y,R(ux<6?'#ffe2a0':'#fffdf0'),(1-q)*1.05,7)}
  X.huzme(t,{gx:s.gx,gy:s.gy,c:'#fffbdc',guc:.36,s:7,r0:80,r1:1500,sik:8,aci:[.55,.75]});
  const mc=mal(['#8fb3b6','#a9c4bb','#c9d6bf','#e9e6c4','#fdf3cf','#fffbe6'],'#fffef2');
  X.bulut(t,{x:1500,y:470,w:760,h:250,s:41,m:mc,gx:s.gx,gy:s.gy,n:110,erit:.22});X.bulut(t,{x:905,y:300,w:360,h:90,s:43,m:mc,gx:s.gx,gy:s.gy,n:50});X.bulut(t,{x:1130,y:612,w:620,h:100,s:45,m:mc,gx:s.gx,gy:s.gy,n:70});X.bulut(t,{x:60,y:600,w:420,h:90,s:47,m:mc,gx:s.gx,gy:s.gy,n:50});X.bulut(t,{x:1780,y:170,w:420,h:90,s:49,m:mc,gx:s.gx,gy:s.gy,n:50});
  X.diskk(t,s.gx,s.gy,52,['#fff0a4','#fffce6'].map(R));
  tepe(t,{f:x=>40+dalga(x,8,460,26,150,8),taban:uf+4,m:mal(['#9dbfae','#b6cdb0','#d0dcb2','#e9e8ba'],'#f8f2c4'),lx:-1,pus:P,s:2});
  tepe(t,{f:x=>Math.max(kurgan(700,260,104,5)(x),kurgan(1060,170,66,6)(x),kurgan(1330,300,120,7)(x),14+dalga(x,9,300,10)),taban:uf+12,m:mal(['#6f9ea3','#8fb29c','#b8c391','#e2d493'],'#fff0b0'),lx:-1.1,pus:P,s:4});
  const L=[-.66,-.5,.45],m3=mal(['#33536f','#4a7086','#71908f','#a9a884','#dcc487','#fbe6a8'],'#fffbd6','#1e3448'),m2=pusla(m3,'#e3e0b0',.24);
  const om=mal(['#8a8450','#b8963f','#e0b148','#f8cf68'],'#fff2a8'),al=mal(['#c4963c','#dcae48','#f0c65f','#fbdc82'],'#fff2b4'),kl=mal(['#c2c39a','#dcd3a4','#efe2b4','#fbf0c8'],'#fffbe2');
  sira(t,{isR:s.isR,y:uf+4,s:21,m:pusla(al,P,.45),om:pusla(om,P,.45),boy:7,ton:[.9,.45],der:30,yel:.7});
  dik(t,s,N.balbal(116,11,L),482,730,{m:m2,w:1,g:.4});dik(t,s,N.balbal(90,12,L,{eg:.14,kafa:.66}),546,724,{m:m2,w:1,g:.4});dik(t,s,N.balbal(80,15,L,{kirik:1,eg:-.1}),1124,722,{m:m2,w:1,g:.4});
  sira(t,{isR:s.isR,y:728,s:22,m:pusla(al,P,.25),om:pusla(om,P,.22),boy:16,ton:[.88,.45],der:46,kul:pusla(kl,P,.2),kulOr:.6,yel:.8,sik:2.2});
  dik(t,s,N.ocak(92,4,L),1160,772,{m:pusla(m3,'#e3e0b0',.3),w:1,g:.45});
  sira(t,{isR:s.isR,y:780,s:23,m:pusla(al,'#fff0c0',.25),om,boy:25,ton:[.9,.5],der:60,kul:kl,kulOr:.55,yel:.85,sik:2.2});
  dik(t,s,N.cadir(104,4,L,{eksik:.2,kece:.42,eg:.04}),792,832,{m:pusla(m3,'#e3e0b0',.08),w:2});dik(t,s,N.ocak(232,8,L,{yan:1,yik:.45}),1482,842,{m:m3,w:3});dik(t,s,N.ors(46,L),1352,848,{m:m3,w:2,g:.45});
  sira(t,{isR:s.isR,y:838,s:24,m:pusla(al,'#fff0c0',.12),om,boy:27,ton:[.9,.55],der:50,kul:kl,kulOr:.52,yel:.85,sik:2});
}};
// ---------------------------------------------------------------- R3 bakır güneş: iri, donuk; kül bulutları önünden geçer
S[3]={L:[.62,-.42,.4],gx:1150,gy:392,yel:.35,tohum:7,golgeC:'#7a4a76',golgeX:-1,gkx:-.55,gky:.5,ortam:'#f6b088',ortamG:.4,kenarG:.7,kisi:[1,-1],zerre:['#ffb27a','#ffe0ba','#f58a55'],isR:'#a0687c',cukur:['#2e1239','#cf8a7c'],basak:.2,
 ciz(t){const s=this,uf=692,P='#f8dcc0';
  s.m={kul:mal(['#5b2f58','#884a62','#b8716c','#dfa083','#f8cba6'],'#fff0d4'),kulu:mal(['#b87b7c','#d9a08e','#f0c5a8','#fde2c6'],'#fff2da'),yar:mal(['#432452','#63315c','#8d455e','#bd655e','#e6946e','#ffc394'],'#ffe6bc'),kesit:mal(['#250f33','#381a42','#54264e','#793755','#a65258','#cf7a62'],'#f5ac7e'),ot:mal(['#44204c','#6e3355','#a5505a','#d98562','#ffba84'],'#ffe9bd'),on:mal(['#260f34','#3d1b45','#5c2a4e'],'#d98562'),komur:mal(['#1f0c2a','#37193e','#592c50'],'#f0ac84')};
  X.gok(t,[[0,'#a25a68'],[160,'#c47468'],[320,'#e0957a'],[470,'#f0b592'],[590,'#f9d3b0'],[uf,'#fde8cd']],{ufuk:uf,s:8,gx:s.gx,gy:s.gy,isik:'#ffd9a8',yay:[420,320],guc:.7,n:30});
  X.huzme(t,{gx:s.gx,gy:s.gy,c:'#ffe6bd',guc:.32,s:12,r0:180,r1:1250,sik:7});
  for(let j=-172;j<172;j++)for(let i=-172;i<172;i++){const d=Math.hypot(i,j)+(noise(i/9,j/9,3)-.5)*1.6;if(d>166)continue;const q=kis((j+166)/332);const c=X.karis('#f07a45','#c8432f',Math.floor((1-q)*5+by(i+999,j+999)*.9)/5.5);t.koy(s.gx+i,s.gy+j,d>162?R('#ffb27c'):c)}
  const mk=mal(['#6d3f66','#8c4d68','#b0606a','#d57f6e','#f3a985','#ffd2a4'],'#ffe6c0'),mk2=pusla(mk,'#f0b592',.28);
  for(const[x,y,w,h,a]of[[1180,352,620,22,3],[1010,446,700,30,9]])X.serit(t,{x,y,w,h,s:a+40,m:mk,alt:0});
  X.bulut(t,{x:1660,y:330,w:760,h:230,s:61,m:mk,gx:s.gx,gy:s.gy,n:120,erit:.3});X.bulut(t,{x:420,y:210,w:980,h:190,s:63,m:mk,gx:s.gx,gy:s.gy,n:120,erit:.35});X.bulut(t,{x:250,y:560,w:620,h:130,s:65,m:mk2,gx:s.gx,gy:s.gy,n:80});X.bulut(t,{x:1240,y:590,w:640,h:84,s:67,m:mk2,gx:s.gx,gy:s.gy,n:80});
  tepe(t,{f:x=>54+dalga(x,13,420,34,140,12),taban:uf+4,m:mal(['#c98279','#dd9a82','#eeb795','#fad3ae'],'#ffe6c4'),lx:1,pus:P,s:2});
  tepe(t,{f:x=>Math.max(kurgan(120,300,130,5)(x),kurgan(560,240,72,6)(x),kurgan(1640,340,150,7)(x),18+dalga(x,14,300,12)),taban:uf+12,m:mal(['#8b3f56','#a84f54','#c86a5a','#e6946f'],'#ffcf9c'),lx:1.1,pus:P,s:4});
  const L=[.66,-.42,.42],m3=mal(['#3b1f4a','#5b2d5a','#853f5a','#b55b58','#e08a68','#ffbd8c'],'#ffe3b4','#25122f'),m2=pusla(m3,'#f0c0a0',.4);
  const om=mal(['#7c4460','#a65a5c','#cf8264','#eeb088'],'#ffe0b0'),al=mal(['#c88a78','#dca68c','#edc2a0','#f8d8b6'],'#ffedcf'),kl=mal(['#c99488','#ddb09c','#ecc9ae','#f8dfc4'],'#fff0d8');
  sira(t,{isR:s.isR,y:uf+6,s:31,m:pusla(al,P,.4),om:pusla(om,P,.5),boy:6,ton:[.9,.45],der:30});
  dik(t,s,N.ocak(86,4,L),842,728,{m:m2,w:1,g:.4});dik(t,s,N.ocak(70,14,L,{yan:-1}),742,722,{m:m2,w:1,g:.4});dik(t,s,N.balbal(86,11,L,{eg:-.1}),1392,724,{m:m2,w:1,g:.4});
  sira(t,{isR:s.isR,y:732,s:32,m:pusla(al,P,.2),om:pusla(om,P,.3),boy:9,ton:[.88,.45],der:46,kul:kl,yel:.4});
  dik(t,s,N.cadir(70,9,L,{eksik:.3}),1212,782,{m:pusla(m3,'#f0c0a0',.3),w:1,g:.4});
  sira(t,{isR:s.isR,y:784,s:33,m:al,om:pusla(om,P,.12),boy:13,ton:[.9,.5],der:60,kul:kl,yel:.4});
  dik(t,s,N.ocak(196,8,L,{yan:-1,yik:.7}),474,832,{m:m3,w:3});dik(t,s,N.cadir(134,4,L,{eksik:.24,kece:.3,eg:-.08}),1500,836,{m:m3,w:2});dik(t,s,N.balbal(150,21,L,{eg:.09,en:.5}),800,834,{m:pusla(m3,'#f0c0a0',.12),w:2,g:.5});
  sira(t,{isR:s.isR,y:838,s:34,m:pusla(al,'#c98a86',.12),om,boy:15,ton:[.9,.55],der:50,kul:kl,yel:.4});
}};
// ---------------------------------------------------------------- R4 buz mavisi şafak: ufukta altın çizgi, ışık sağdan
S[4]={L:[-.6,-.45,.45],gx:1512,gy:668,yel:-.4,yarda(t){dik(t,this,N.ocak(206,13,[-.68,-.42,.42],{yan:1,yik:.45}),1792,O.YAR+9,{m:mal(['#1e4a7c','#2f6797','#5289ae','#86adb9','#c3cdb4','#f6e6a4'],'#fffbc8','#112c50'),w:3,gol:0})},tohum:9,golgeC:'#6f9cc4',golgeX:-1.5,gkx:-1,gky:.3,ortam:'#c4e2ea',ortamG:.22,kenarG:.7,kisi:[1,-1],zerre:['#fff6b8','#ffffff','#d8fbf4'],isR:'#5f86a0',cukur:['#103863','#9fd0d2'],basak:.3,
 ciz(t){const s=this,uf=690,P='#fbf3c4';
  s.m={kul:mal(['#3f6d94','#6b93ac','#9fb7b8','#cfd3bf','#f3ebbf'],'#fffbd4'),kulu:mal(['#86a9bd','#adc5cb','#d4ddd0','#f4efd0'],'#fffbdc'),yar:mal(['#1d4a7a','#30699a','#5790b4','#90b7bf','#cdd6bc','#f8eab0'],'#fffbcc'),kesit:mal(['#0f2b50','#173c68','#255482','#417598','#6f9aa9','#a4b9ac'],'#e9dfa4'),ot:mal(['#23506e','#4b7676','#8c9a72','#cdbf74','#f6e08a'],'#fffcc4'),on:mal(['#0f2f52','#1f4c66','#3f6c70'],'#cdbf74'),komur:mal(['#0f2340','#203e5e','#3d617c'],'#f0e4a4')};
  X.gok(t,[[0,'#3479bd'],[140,'#4a9bd0'],[290,'#74c0dc'],[430,'#a6dede'],[540,'#d3efd8'],[620,'#f3f6cf'],[660,'#fff0a0'],[uf,'#ffe27c']],{ufuk:uf,s:14,gx:s.gx,gy:s.gy,isik:'#fff7bf',yay:[420,170],guc:.9,n:34});
  const mb=mal(['#6fb0d6','#92cbe0','#b9e2e6','#def2e6','#fbf8d6','#fff4b4'],'#fffbd8');
  for(const[x,y,w,h,a]of[[420,120,1300,40,71],[1300,70,900,28,72],[1500,214,1100,40,73],[360,262,820,24,74],[1060,348,900,20,75],[300,430,560,14,77]])X.serit(t,{x,y,w,h,s:a,m:mb});
  X.huzme(t,{gx:s.gx,gy:s.gy,c:'#fff8cc',guc:.38,s:22,r0:70,r1:1300,sik:7});
  const mc=mal(['#7fb5d6','#a0cfe0','#c8e8e4','#eef6dc','#fff6c2'],'#fffce0');X.bulut(t,{x:260,y:640,w:900,h:120,s:81,m:mc,gx:s.gx,gy:s.gy,n:110,erit:.4});X.bulut(t,{x:1010,y:652,w:520,h:60,s:83,m:mc,gx:s.gx,gy:s.gy,n:70,erit:.4});
  X.diskk(t,s.gx,s.gy,46,['#fff4a6','#fffef0'].map(R));
  tepe(t,{f:x=>34+dalga(x,23,420,24,140,8),taban:uf+4,m:mal(['#8fc0d6','#aed5dc','#d2e8d8','#f1f3cd'],'#fff6bd'),lx:1,pus:P,s:2});
  tepe(t,{f:x=>Math.max(kurgan(860,280,110,5)(x),kurgan(1130,150,58,6)(x),kurgan(330,260,84,7)(x),12+dalga(x,24,300,9)),taban:uf+12,m:mal(['#4f8fbd','#72acc8','#a3ccd0','#d9e6cb'],'#fff3ae'),lx:1.1,pus:'#e9f1d2',s:4});
  const L=[.68,-.42,.42],m3=mal(['#1e4a7c','#2f6797','#5289ae','#86adb9','#c3cdb4','#f6e6a4'],'#fffbc8','#112c50'),m2=pusla(m3,'#d5e8dc',.42);
  const om=mal(['#4f7480','#7c8f78','#b3ab70','#e6cf78'],'#fff2ac'),al=mal(['#8fa9b0','#afbdb6','#cdd0b9','#ebe2b8'],'#fffbd0'),kl=mal(['#879ba6','#a8b4b6','#c6cbc0','#e6dfc4'],'#fffbdc');
  sira(t,{isR:s.isR,y:uf+6,s:41,m:pusla(al,P,.35),om:pusla(om,P,.4),boy:6,ton:[.9,.4],der:30,yel:-.4});
  dik(t,s,N.cadir(62,7,L,{eksik:.3}),1130,728,{m:m2,w:1,g:.4});dik(t,s,N.ocak(92,4,L,{yan:-1}),700,730,{m:m2,w:1,g:.4});
  sira(t,{isR:s.isR,y:732,s:42,m:pusla(al,P,.15),om:pusla(om,P,.2),boy:10,ton:[.88,.42],der:46,kul:kl,yel:-.45});
  dik(t,s,N.ocak(150,16,L,{yan:-1,yik:.5}),484,784,{m:pusla(m3,'#d5e8dc',.2),w:2,g:.5});
  sira(t,{isR:s.isR,y:782,s:43,m:al,om,boy:14,ton:[.9,.48],der:60,kul:kl,yel:-.45});
  dik(t,s,N.balbal(172,5,L,{eg:-.1,en:.5,kafa:.64}),806,836,{m:m3,w:2});dik(t,s,N.ors(48,L),1132,826,{m:m3,w:2,g:.45});
  sira(t,{isR:s.isR,y:838,s:44,m:al,om,boy:16,ton:[.86,.5],der:50,kul:kl,yel:-.45});
}};
function yap(a){const t=new X.T(),s=S[a];s.ciz(t);O.golgeDus(t);t.iz=3;if(s.yarda)s.yarda(t);O.kesit(t,s);O.otlar(t,s);O.kulUcus(t,s,150);O.kisiler(t,s);O.on(t,s);return t}
if(require.main===module){const d=process.argv[3]||path.join(__dirname,'..');for(const a of process.argv[2]){const z=Date.now(),t=yap(a);X.pngYaz(path.join(d,`renkli_${a}.png`),W,H,t.d);console.log(a,Date.now()-z,'ms')}}
module.exports={S,yap};
