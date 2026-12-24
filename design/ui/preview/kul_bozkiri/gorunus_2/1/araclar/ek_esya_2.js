// node ek_esya_2.js: 3. odanın 24 Aralık 01.35 düzeni için iki dayanak. ek_esya.js ile aynı yapım.
// ayak_catal: ağacın durduğu kaya sahanlığın altındaki çapraz iki tomruk · ayak_dikme: asılı kaya duvarı alttan tutan iki dikme
const I=require('./isik.js'),E=require('./esya.js'),{Hacim,MZ:M,Tuval,nes}=I,{halat,sarkan,agac}=E;
const cik=(ad,H,W,H0,o={})=>{const b=nes(H,{rimEsik:6,...o}),t=new Tuval(W,H0);t.res(b,H.ox??0,H0-1);t.yaz(ad+'.png');console.log(ad,W,H0)};
{const W=340,H0=404,H=new Hacim(W,H0,170,H0-1,.04),Y=y=>H0-1-y;
 H.boru([-118,-8,4],[64,Y(4),4],11,9.2,M.AHSAP,{s:71,doku:agac(71)});H.boru([126,-8,-6],[-70,Y(10),-6],10.4,8.8,M.AHSAP,{s:72,doku:agac(72)});
 H.boru([-104,Y(300),10],[112,Y(292),10],6.8,6.2,M.AHSAP,{s:73,bas:1,doku:agac(73)});
 halat(H,0,Y(142),19,16,6);halat(H,-84,Y(300),15,11,4);halat(H,84,Y(293),15,11,4);sarkan(H,38,Y(300),14,40,6);cik('ayak_catal',H,W,H0,{pus:.04})}
{const W=400,H0=202,H=new Hacim(W,H0,200,H0-1,.04),Y=y=>H0-1-y;
 H.boru([-190,Y(14),8],[188,Y(12),8],11,10.4,M.AHSAP,{s:81,bas:1,doku:agac(81)});
 H.boru([-128,-8,0],[-120,Y(8),0],11.5,10.6,M.AHSAP,{s:82,doku:agac(82)});H.boru([136,-8,0],[128,Y(8),0],11.5,10.8,M.AHSAP,{s:83,doku:agac(83)});
 H.boru([-122,Y(96),-6],[-44,Y(22),-6],6.6,6,M.AHSAP,{s:84,doku:agac(84)});H.boru([130,Y(100),-6],[52,Y(22),-6],6.6,6,M.AHSAP,{s:85,doku:agac(85)});
 halat(H,-121,Y(15),19,14,5);halat(H,128,Y(14),19,14,5);halat(H,-123,Y(98),15,12,4);halat(H,131,Y(102),15,12,4);cik('ayak_dikme',H,W,H0,{pus:.04})}
