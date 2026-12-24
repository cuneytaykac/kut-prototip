// node ek_esya.js: oyunda gereken ek ahşap parçalar. Hepsi esya.js'teki iskele, sahanlık ve halatla aynı yapım.
// sahanlik_4: dört hücrelik basamak · ayak_kol, ayak_kiris: 3. oda · ayak_sehpa_1/2: 2. odanın deresi · bayrak_direk
const I=require('./isik.js'),E=require('./esya.js'),{Hacim,MZ:M,Tuval,R,nes,altKes,teslim,PL,birik,rng}=I,{halat,sarkan,agac}=E;
const ip=(H,x,y0,y1,z)=>{for(let j=-2;j<=2;j++)H.boru([x+j*4.2-2,y0,z],[x+j*4.2+2,y1,z],2.2,2.2,M.IP,{s:j+9,doku:t=>((t/3.1)%1<.35?-.42:.12)})};
const cik=(ad,H,W,H0,o={})=>{const b=nes(H,{rimEsik:6,...o}),t=new Tuval(W,H0);t.res(b,H.ox??0,H0-1);t.yaz(ad+'.png');console.log(ad,W,H0)};
{const[t,ax,ay]=E.sahanlik(4,11);console.log('sahanlik_4',teslim(t,'sahanlik_4',ax,ay))}
{// ayak_kol: kaya sahanlığın üstüne dikilmiş direk, öne uzanan kiriş; üstünde sahanlık durur. Sol üst: (sahanlığın solu - 56 birim, altı)
 const W=430,H0=350,H=new Hacim(W,H0,0,H0-1,.04),Y=y=>H0-1-y;
 H.boru([150,Y(H0+8),-2],[146,Y(8),-2],12,11,M.AHSAP,{s:21,doku:agac(21)});H.boru([96,Y(16),6],[424,Y(12),6],11,11.5,M.AHSAP,{s:22,bas:1,doku:agac(22)});
 H.boru([152,Y(176),8],[318,Y(24),8],8,7.4,M.AHSAP,{s:23,doku:agac(23)});H.boru([92,Y(H0+4),4],[143,Y(214),6],7,6.2,M.AHSAP,{s:24,doku:agac(24)});
 ip(H,148,Y(34),Y(-2),18);ip(H,322,Y(32),Y(0),18);halat(H,151,Y(180),14,14,5);halat(H,146,Y(216),13,13,4);sarkan(H,388,Y(26),16,46,4);cik('ayak_kol',H,W,H0)}
{// ayak_kiris: uzun toprak saçağın altındaki kirişler ve kaya yüzüne dayanan iki payanda
 const W=700,H0=300,H=new Hacim(W,H0,0,H0-1,.04),Y=y=>H0-1-y;
 H.boru([10,Y(20),6],[W+10,Y(14),6],12,13,M.AHSAP,{s:31,bas:1,doku:agac(31)});H.boru([W+8,Y(262),2],[404,Y(26),2],9.5,8.6,M.AHSAP,{s:32,doku:agac(32)});H.boru([W+8,Y(176),-4],[548,Y(26),-4],7.4,6.8,M.AHSAP,{s:33,doku:agac(33)});
 for(const x of[60,210,400,548])ip(H,x,Y(34),Y(-2),18);sarkan(H,120,Y(30),16,52,2);sarkan(H,300,Y(30),16,34,5);cik('ayak_kiris',H,W,H0)}
for(const[ad,H0,s,ort]of[['ayak_sehpa_1',236,41,1],['ayak_sehpa_2',300,51,0]]){// dereye çakılmış sehpa: iki eğik ayak, ara kiriş, çapraz payanda; dibi çatlak çamurda
 const W=300,H=new Hacim(W,H0,150,H0-1,.04),Y=y=>H0-1-y;
 H.boru([-112,-8,0],[-92,Y(6),0],10.5,9.6,M.AHSAP,{s,doku:agac(s)});H.boru([116,-8,0],[94,Y(6),0],10.5,9.4,M.AHSAP,{s:s+1,doku:agac(s+1)});
 H.boru([-126,Y(14),8],[126,Y(12),8],9.5,9,M.AHSAP,{s:s+2,bas:1,doku:agac(s+2)});H.boru([-108,Y(H0*.60),9],[109,Y(H0*.62),9],6.6,6,M.AHSAP,{s:s+3,doku:agac(s+3)});
 if(ort)H.boru([-104,Y(H0*.57),-6],[88,Y(24),-6],6,5.4,M.AHSAP,{s:s+4,doku:agac(s+4)});else{H.boru([102,Y(H0*.57),-6],[-90,Y(26),-6],6.2,5.6,M.AHSAP,{s:s+4,doku:agac(s+4)});sarkan(H,40,Y(H0*.60),14,44,3)}
 halat(H,-93,Y(15),19,13,5);halat(H,95,Y(14),19,13,5);halat(H,-105,Y(H0*.60),15,11,4);halat(H,106,Y(H0*.62),15,11,4);cik(ad,H,W,H0,{pus:.06})}
{// bayrak direği: rüzgâra yatmış ince sırık, dibi taşla sıkıştırılmış; bezi ayrı (bayrak_bez)
 const H=new Hacim(140,340,50,300,.08);H.boru([0,-6,0],[11,150,0],6.2,5.4,M.AHSAP,{s:61,doku:agac(61)});H.boru([11,150,0],[25,284,0],5.4,4.2,M.AHSAP,{s:62,kirik:4,doku:agac(62)});
 halat(H,17,196,6,7.5,4,1.1);halat(H,24,270,5,6.8,3,1);E.kayaTop(H,[-13,7,8],12,8,10,63);E.kayaTop(H,[12,6,10],10,7,9,64);E.kayaTop(H,[1,5,16],8,6,8,65);
 const t=new Tuval(140,340);t.res(altKes(nes(H,{rimEsik:5}),2),50,300);birik(t,50,301,24,40,5,66);console.log('bayrak_direk',teslim(t,'bayrak_direk',50,300))}
