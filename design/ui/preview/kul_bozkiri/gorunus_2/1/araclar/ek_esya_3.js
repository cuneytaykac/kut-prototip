// node ek_esya_3.js: 3. odanın gözcü kulesi. Ağır olanı ağır olan taşır: kalın kütük ayak, düz tabla, yere inen direk. ek_esya.js ile aynı yapım.
// kule_duvar, kule_ayak: soldaki dar duvar · kutuk_duvar, kutuk_ayak: bacanın duvarı · ayak_kule: ağaçlı tabla · ayak_sehpa_3: küçük gözcü sehpası
const I=require('./isik.js'),E=require('./esya.js'),{Hacim,MZ:M,Tuval,nes}=I,{halat,agac}=E;
const cik=(ad,H,W,H0,o={})=>{const b=nes(H,{rimEsik:6,...o}),t=new Tuval(W,H0);t.res(b,H.ox??0,H0-1);t.yaz(ad+'.png');console.log(ad,W,H0)};
const kutuk=(H,a,b,r,s,o={})=>H.boru(a,b,r,o.r2??r*.94,M.AHSAP,{s,doku:agac(s),...(o.bas?{bas:1}:{})});
{// soldaki dar duvar (16 x 160 birim): iki kalın kütük yan yana, üç yerinden bağlı
 const W=92,H0=668,H=new Hacim(W,H0,46,H0-1,.04),Y=y=>H0-1-y;
 kutuk(H,[-16,-12,0],[-15.5,Y(3),0],17.6,101,{r2:16.6,bas:1});kutuk(H,[16,-12,1],[15.5,Y(0),1],17.6,102,{r2:16.4,bas:1});
 for(const y of[46,238,432,650]){halat(H,-15.5,Y(y),20,14,5);halat(H,15.5,Y(y+3),20,14,5)}cik('kule_duvar',H,W,H0)}
{// aynı iki kütük basamağın altından yere iner; yandan payanda, iki ara bağ
 const W=300,H0=724,H=new Hacim(W,H0,200,H0-1,.04),Y=y=>H0-1-y;
 kutuk(H,[-26,-10,0],[-16,Y(-8),0],18,103,{r2:17});kutuk(H,[26,-10,1],[16,Y(-8),1],18,104,{r2:17});
 kutuk(H,[-172,-10,-8],[-18,Y(330),-8],12,105,{r2:10.6});kutuk(H,[-96,Y(540),-4],[24,Y(536),-4],8.6,106,{r2:8});
 for(const y of[60,250,520]){halat(H,-20-y/110,Y(y),21,15,5);halat(H,20+y/110,Y(y+3),21,15,5)}halat(H,-24,Y(338),22,16,5);cik('kule_ayak',H,W,H0,{pus:.03})}
{// bacanın duvarı (32 x 176 birim): dört kütük, önünde üç enine bağ
 const W=156,H0=744,H=new Hacim(W,H0,78,H0-1,.04),Y=y=>H0-1-y;
 [-48,-16,16,48].forEach((x,i)=>kutuk(H,[x,-12,i%2],[x+(i-1.5)*.4,Y(-6),i%2],17,110+i,{r2:16.6}));
 for(const[y,s]of[[112,114],[372,115],[632,116]]){kutuk(H,[-60,Y(y+3),17],[60,Y(y),17],9.4,s,{r2:9,bas:1});for(const x of[-48,48])halat(H,x,Y(y+1),13,15,4)}cik('kutuk_duvar',H,W,H0)}
{// duvarın dış iki kütüğü yere iner, basamağın ucunda bir dikme daha; aralarından geçilir
 const W=440,H0=212,H=new Hacim(W,H0,280,H0-1,.04),Y=y=>H0-1-y;                 // 0: duvarın ortası (768)
 kutuk(H,[-50,-10,0],[-48,Y(-6),0],19,121,{r2:17.6});kutuk(H,[50,-10,0],[48,Y(-6),0],19,122,{r2:17.6});kutuk(H,[-262,-10,0],[-256,Y(6),0],17,123,{r2:16});
 kutuk(H,[-276,Y(18),12],[70,Y(16),12],14,124,{r2:13.4,bas:1});kutuk(H,[-254,Y(118),-6],[-172,Y(28),-6],9.4,125,{r2:8.6});kutuk(H,[-52,Y(118),-6],[-134,Y(28),-6],9.4,126,{r2:8.6});
 for(const x of[-257,-48,48])halat(H,x,Y(18),24,19,6);halat(H,-259,Y(122),20,15,4);halat(H,-49,Y(122),22,15,4);cik('kutuk_ayak',H,W,H0,{pus:.03})}
{// dört ayaklı kule (112 birim): önde iki kalın ayak, arkada iki ince; çapraz bağ, üstünde tablayı taşıyan çifte kiriş
 const W=380,H0=460,H=new Hacim(W,H0,190,H0-1,.04),Y=y=>H0-1-y;
 kutuk(H,[-96,-10,-26],[-70,Y(16),-26],12.5,131,{r2:11.6});kutuk(H,[96,-10,-26],[70,Y(16),-26],12.5,132,{r2:11.6});
 kutuk(H,[-156,-10,0],[-108,Y(8),0],19,133,{r2:17});kutuk(H,[156,-10,0],[108,Y(8),0],19,134,{r2:17});
 kutuk(H,[-140,Y(330),12],[118,Y(96),12],10,135,{r2:9});kutuk(H,[140,Y(330),-10],[-118,Y(96),-10],10,136,{r2:9});
 kutuk(H,[-152,Y(348),14],[152,Y(344),14],11,137,{r2:10.4,bas:1});kutuk(H,[-142,Y(16),16],[142,Y(13),16],15,138,{r2:14.4,bas:1});
 for(const[x,y,w]of[[-110,16,23],[110,15,23],[-144,348,24],[144,345,24],[-120,98,21],[120,98,21]])halat(H,x,Y(y),w,17,5);halat(H,-4,Y(212),14,13,4);cik('ayak_kule',H,W,H0,{pus:.03})}
{// küçük sahanlığın gözcü sehpası: iki yana açılan ayak, iki ara bağ, çapraz
 const W=220,H0=436,H=new Hacim(W,H0,110,H0-1,.04),Y=y=>H0-1-y;
 kutuk(H,[-82,-10,0],[-46,Y(4),0],13,141,{r2:11.6});kutuk(H,[82,-10,0],[46,Y(4),0],13,142,{r2:11.6});
 kutuk(H,[-74,Y(300),8],[56,Y(140),8],7.4,143,{r2:6.8});kutuk(H,[-60,Y(138),10],[60,Y(136),10],8,144,{r2:7.6,bas:1});kutuk(H,[-78,Y(302),10],[78,Y(300),10],8.4,145,{r2:8,bas:1});kutuk(H,[-62,Y(10),12],[62,Y(9),12],9.6,146,{r2:9.2,bas:1});
 for(const[x,y]of[[-48,10],[48,10],[-57,138],[57,137],[-71,302],[71,301]])halat(H,x,Y(y),16,13,4);cik('ayak_sehpa_3',H,W,H0,{pus:.03})}
