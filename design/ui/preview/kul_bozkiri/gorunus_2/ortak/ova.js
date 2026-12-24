// Ova: geniş kül düzlükleri, tek tek ot adaları, uzakta oba kalıntıları. Dövüşün arkası sakin kalsın diye ince doku yalnız adaların kıyısında.
// node ova.js <1|3> [uzak|orta|tepe]
const{kis,sm,adim,kar,mod,hash,rng,karo,pn,karis,by,ton,ara,T,Kagit}=require('./t.js');const no=process.argv[2]||'1',ne=process.argv[3],R=require(`./renk_${no}.js`),C=R.ova,CIK=`${__dirname}/../${no}/steppe/`;
const UF=600,GY=960,KAT=y=>{const p=(y-UF)/(GY-UF);return[p,1/(Math.max(p,.004)*.93+.07)]};// p: 0 ufuk, 1 basılan zemin; z: uzaklık
const pus=p=>C.pusGuc*Math.pow(1-kis(p/1.05),1.7);
function ova({ad,L,ust,y1,kenar,tohum,ada}){const H=y1-ust,t=new T(L,H),ot=new T(L,H),boy=new T(L,H),{N,F}=karo(L,0);
 // uzaklığa göre boyu değişen, yana dikişsiz dönen gürültü
 const alan=(sx,sz,s,o)=>(x,y)=>{const[,z]=KAT(y),w=sx/z,tt=Math.log2(L/w/2),D=Math.log(z)*150*sx/(sz*L)*2;let a=0,n=0;for(let j=Math.max(0,Math.ceil(tt-1));j<=tt+o&&j<14;j++){const i=j-tt,g=i<0?.5*sm(i+1):.5*Math.pow(.5,i)*(i>o-1?o-i:1);if(g<=0)continue;const P=2*2**j;a+=g*pn(x*P/L,D*2**j*.5,P,0,s+j*17);n+=g}return a/n};
 const fa=alan(980,40,tohum,5),fs_=alan(1300,26,tohum+300,3),ft=alan(300,20,tohum+600,3);
 // ışık havuzu: bulutun yırtığından düşen güneş; uzakta geniş, dövüşün arkasında seyrek
 const fI=C.isik?alan(2300,46,tohum+900,2):0,isk=C.isik?(x,y)=>{const[p]=KAT(Math.max(y,UF+3));return Math.round((adim(.545,.585,fI(x,Math.max(y,UF+3))+(N(x,y,40,9,tohum+31)-.5)*.02)*(1-.72*adim(.50,.92,p))+(by(x,y)-.5)*.10)*9)/9}:()=>0;
 const G=new Float32Array(L*(H+40)),gy=y=>y-ust+20;for(let y=ust-20;y<y1+20;y++){const yy=Math.max(y,UF+3);for(let x=0;x<L;x++)G[gy(y)*L+x]=fa(x,yy)-ada-.03*kis((yy-UF)/360)+(N(x,y,17,4,tohum+7)-.5)*(C.yumusak?.060:.035)+(C.yumusak?((N(x,y,74,11,tohum+8)-.5)*.075+(N(x,y,210,20,tohum+9)-.5)*.06)*kis((yy-UF)/160):0)}
 // yanık: ot adasının kıyısında kara anız öbekleri
 const fy_=C.yanik?alan(620,15,tohum+1200,3):0,yan=C.yanik?(x,y,q)=>q<=0?0:adim(.535,.60,fy_(x,Math.max(y,UF+3)))*adim(-.01,.015,q)*(1-adim(.05,.12,q)):()=>0;
 const g=(x,y)=>{const Y=gy(y|0);return Y<0||Y>=H+40?-1:G[Y*L+mod(x|0,L)]};
 const bas=x=>kenar?kenar+Math.round((N(x,1,640,99,81)-.5)*16+(N(x,2,150,99,82)-.5)*7):ust;
 for(let y=ust;y<y1;y++){const[p,z]=KAT(y),h=pus(p),bh=2+Math.min(p,1.2)*15;for(let x=0;x<L;x++){if(y<bas(x))continue;let c;const q=g(x,y),sw=fs_(x,y),ince=ft(x,y),ik=kis(isk(x,y)),iR=(a,b,v)=>ik>0?karis(ton(a,v,x,y,.5),ton(b,v,x,y,.5),ik):ton(a,v,x,y,.5),I=C.isik||C;
   if(q>0){// ada: geniş, yumuşak ton; arkaya doğru açılır (ışık arkadan)
    const kiyi=kis(q/.10),v=.30+.62*(sw-.32)+(1-kiyi)*.20+(ince-.5)*.34;c=iR(C.ot,I.ot,v);const yk=Math.round((yan(x,y,q)+(by(x,y)-.5)*.16)*6)/6;if(yk>0)c=karis(c,C.yanik,.80*Math.min(1,yk));
    if(C.is){const w=.042*(.30+1.5*N(x,y,60,14,tohum+64)),m=Math.round((kis((1-q/w)*1.7)+(by(x,y)-.5)*.14)*7)/7;if(m>0)c=karis(c,C.yanik,Math.min(.90,m*.9)*kis(.30+p*1.9))}
    else if(C.yumusak&&q<C.yumusak){const m=Math.round(((1-q/C.yumusak)*.85+(by(x,y)-.5)*.30)*7)/7;if(m>0)c=karis(c,iR(C.kul,I.kul,.50+(sw-.5)*.7),Math.min(.9,m))}}
   else{// kül düzlüğü: uzun, yatık dalgalar
    let v=.56+(sw-.5)*.95+(ince-.5)*.42;
    // rüzgâr izi: kısa, kırık, yatık çizgiler; öbek öbek
    if(p>.10&&N(x,y,260/z,34/z+6,tohum+21)>.56){const aralik=4+9*Math.min(p,1.1),fz=(y+N(x,y,120/z+8,40,tohum+22)*aralik*2.6)/aralik,e=fz-Math.floor(fz);if(e<1.05/aralik*1.2&&N(x,Math.floor(fz)*31,46/z+6,99,tohum+23)>.42)v-=.17*(C.iz??1);else if(e>1-1.2/aralik&&N(x,Math.floor(fz+1)*31,46/z+6,99,tohum+23)>.42)v+=.12*(C.iz??1)}
    c=iR(C.kul,I.kul,v);const hs=hash(x>>1,y,tohum+25);if(p>.3&&hs<.0035)c=C.kulIz;else if(p>.3&&hash(x>>1,y+1,tohum+25)<(C.yumusak?.0014:.0035))c=C.kulUc;
    if(C.is){const w=.092*(.25+1.5*N(x,y,90,20,tohum+65)),m=Math.round((kis((1+q/w)*1.7)+(by(x,y)-.5)*.14)*7)/7,le=adim(.52,.80,fs_(x+400,y))*.18,ko=hash(x>>1,y>>(p>.5?1:0),tohum+67)<.009*kis(p*1.5)?.55:0,a=Math.max(Math.min(.90,m*.9),Math.round(le*8+(by(x,y)-.5)*.5)/8,ko);if(a>0)c=karis(c,C.yanik,a*kis(.30+p*1.9))}
    else if(C.yumusak&&q>-C.yumusak*.8){const m=Math.round(((1+q/(C.yumusak*.8))*.40+(by(x,y)-.5)*.26)*7)/7;if(m>0)c=karis(c,iR(C.ot,I.ot,.45),Math.min(.5,m))}
    // adanın bize düşen gölgesi
    for(let k=1;k<=4;k++){const a=k*bh*.42;if(g(x-a*.35,y-a)>0){c=karis(c,ik>0?karis(C.golge,I.golge,ik):C.golge,(C.yumusak?.24-.05*k:.50-.09*k)*kis(p*2.4+.3));break}}}
   t.koy(x,y-ust,karis(c,C.pus,Math.round((h+(by(x,y)-.5)*.05)*22)/22))}}
 // ot: yalnız adanın ışıklı arka kıyısında ve bize bakan dibinde. Arkadan öne
 const koy=(x,y,c,dip)=>{const X=mod(x|0,L),Y=(y|0)-ust;ot.koy(X,Y,c);const i=boy.i(X,Y);if(i>=0){const b=kis((dip-y)*8,0,255);boy.d[i]=boy.d[i+1]=boy.d[i+2]=b;boy.d[i+3]=1}};
 const r=rng(tohum+40);let say=0;for(let y=ust;y<y1+10;y++){const[p,z]=KAT(y),h=pus(p),bh=2+Math.min(p,1.25)*17,P=c=>karis(c,C.pus,h),uc=C.otUc.map(P),R0=C.ot.map(P),dip=P(C.otDip);for(let x=0;x<L;x++){if(y<bas(x)+1)continue;const q=g(x,y);if(C.yanik&&q<=0&&q>-(C.is?.045:.16)&&p>.10&&N(x,y,90/z+8,16/z+5,tohum+61)>(C.is?.40:.66)&&hash(x,y,tohum+62)<(C.is?.007:.007+.005*kis(p))*(1-.45*kis(p))){const b=(2+Math.min(p,1.2)*8)*r(.5,1.1),e=(r()-.4)*.8,c=P(karis(C.yanik,C.kul[1],C.is?r(.30,.62):r(.50,.80)));for(let j=0;j<b;j++){koy(x+e*j,y-j,c,y);if(p>.55&&j<b*.5)koy(x+e*j+1,y-j,c,y)}say++}if(q<=0)continue;const Iv=C.isik&&isk(x,y)>.5?[C.isik.otUc.map(P),C.isik.ot.map(P),P(C.isik.otDip)]:null;const arka=g(x,y-1)<=0,on=g(x,y+1)<=0,seyrek=p>.28&&hash(x,y,tohum+3)<.0016+.0022*kis(p)&&N(x,y,60,16,tohum+9)>.52;if(!arka&&!on&&!seyrek)continue;if(C.yumusak&&!seyrek&&N(x,y,46,12,tohum+63)<(C.is?.64:.53))continue;if(hash(x,y,tohum+4)<(on?.45:.25)+.45*(1-adim(.02,.22,p)))continue;
   const yk=yan(x,y,q)>.45,kume=(.45+.85*N(x,y,26,60,tohum+11))*(yk?.42:1),b=bh*kume*r(.55,1.1)*(on?.72:seyrek?.7:1),eg=r(.25,.75);say++;for(let j=0;j<b;j++){const u=j/b,X=x+eg*b*.55*u*u,c=yk?P(karis(C.yanik,C.kul[1],.40)):u>.60?(Iv?Iv[0]:uc)[u>.82?0:1]:(Iv?Iv[1]:R0)[kis(((on?.0:.35)+u*1.0)*R0.length|0,0,R0.length-1)];koy(X,y-j,seyrek?karis(c,R0[2],.45):on&&u<.25?(Iv?Iv[2]:dip):c,y);if(p>.55&&u<.45)koy(X+1,y-j,seyrek?(Iv?Iv[1]:R0)[2]:on?(Iv?Iv[2]:dip):(Iv?Iv[1]:R0)[1],y)}}}
 return{t,ot,boy,g,bas,say}}
const birles=(t,ot)=>{t.bas(ot,0,0);return t},Y=(a,t)=>t.yaz(CIK+a+'.png'),z0=Date.now();
// ---- uzaktaki kalıntılar: tek renk silüet, ışıklı üst kenar, dibi pusa karışır. u: insan boyunun piksel karşılığı
const KL={
 cadir(k,x,y,u,s){// çökmüş keçe çadır: kubbenin yarısı ayakta, çıtaları açıkta
  const w=u*2.3,h=u*1.45;const P=[[x-w,y]];for(let i=0;i<=20;i++){const t=i/20,X=x-w+t*w*1.25,b=h*Math.pow(Math.sin(Math.min(t*1.35,1.57)),.7)*(1-adim(.72,1,t)*(.35+.3*hash(i,s,1)));P.push([X,y-b])}P.push([x+w*.30,y]);k.cok(P,1);
  for(let i=0;i<7;i++){const a=x+w*(.22+i*.12),b=y-h*(.95-i*.10)*(hash(i,s,3)<.3?.55:1);k.ciz(a,y,a-w*.10,b,u*.07,u*.05,1)}k.ciz(x+w*.15,y-h*.92,x+w*.98,y-h*.22,u*.06,u*.05,1);k.ciz(x+w*.2,y-h*.52,x+w*1.02,y-h*.10,u*.05,u*.05,1);k.ciz(x-w*.15,y-h*.9,x-w*.32,y-h*1.32,u*.07,u*.04,1)},
 iskelet(k,x,y,u,s){// yanmış çadırın yalnız çıtaları
  const w=u*1.9,h=u*1.5;for(let i=0;i<=9;i++){const t=i/9,a=x-w+2*w*t,kir=hash(i,s,5)<.3?.45+.3*hash(i,s,6):1;const T=[kar(a,x+(t-.5)*w*.35,.5*kir*1.1),y-h*.72*kir],U=[x+(t-.5)*w*.34,y-h];k.ciz(a,y,T[0],T[1],u*.075,u*.06,1);if(kir===1)k.ciz(T[0],T[1],U[0],U[1],u*.06,u*.05,1)}
  k.ciz(x-w*.2,y-h,x+w*.2,y-h*1.03,u*.12,u*.10,1);k.ciz(x-w*.93,y-h*.30,x+w*.42,y-h*.34,u*.05,u*.05,1);k.cok([[x-w,y],[x-w*.8,y-h*.34],[x-w*.42,y-h*.42],[x-w*.30,y-h*.12],[x-w*.1,y]],1)},
 kagni(k,x,y,u){// devrik kağnı: tekeri havada, oku göğe bakar
  k.alan(x-u,y-u*1.5,x+u,y,(a,b)=>{const d=Math.hypot(a-x,b-(y-u*.62))/(u*.62);return d<1&&(d>.80||Math.abs((a-x)*.5+(b-y+u*.62)*.86)<u*.07||d<.2||Math.abs((a-x)*.86-(b-y+u*.62)*.5)<u*.06)?[1,.5]:null});k.ciz(x-u*.9,y-u*.2,x+u*1.1,y-u*.95,u*.16,u*.16,1);k.ciz(x+u*1.0,y-u*.9,x+u*2.5,y-u*1.75,u*.13,u*.07,1);k.ciz(x+u*2.2,y-u*1.85,x+u*2.55,y-u*1.45,u*.07,u*.07,1);k.ciz(x+u*.1,y-u*.62,x+u*.1,y-u*1.25,u*.09,u*.07,1);k.ciz(x+u*.6,y-u*.78,x+u*.62,y-u*1.4,u*.09,u*.07,1)},
 kurgan(k,x,y,u,s){// mezar tepesi: yatık tümsek, üstünde tek dikili taş, çevresinde taş halka
  const w=u*5.2,h=u*1.35;k.alan(x-w,y-h*1.2,x+w,y,(a,b)=>{const t=(a-x)/w,q=h*Math.pow(Math.max(0,1-t*t),1.6)*(1+.06*Math.sin(t*9+s));return y-b<q?[2,.55-(t+.2)*.35-(y-b)/h*.0]:null});k.cok([[x-u*.20,y-h+2],[x-u*.24,y-h-u*.75],[x-u*.05,y-h-u*1.0],[x+u*.17,y-h-u*.85],[x+u*.20,y-h+2]],1);for(let i=0;i<13;i++){const a=x-w*.95+i*w*.158+hash(i,s,2)*u*.3,q=u*(.12+.16*hash(i,s,4));k.cok([[a-q,y+1],[a-q*.7,y-q*1.5],[a+q*.4,y-q*1.8],[a+q,y+1]],1)}},
 yigin(k,x,y,u,s){// kül yığını: rüzgâr soldan, sırtı yatık, sağı dik
  const w=u*(1.7+hash(s,1,3)*1.4),h=u*(.42+.25*hash(s,2,3));k.alan(x-w,y-h*1.2,x+w,y+h*.22,(a,b)=>{const t=(a-x)/w,q=t<.2?(t+1)/1.2:(1-t)/.8;if(q<=0||q>1)return null;const e=h*Math.pow(Math.sin(q*1.5708),1.7)*(.9+.14*Math.sin(t*7+s)),al=h*.20*Math.sqrt(1-t*t),d=(y-b);return d<e&&d>-al?[2,.92-(1-d/(e+.01))*.45-(t>.2?(t-.2)*.55:0)+(Math.sin(t*22+d*.35+s)*.5)*.06]:null})},
 balbal(k,x,y,u,s){const e=(hash(s,1,8)-.5)*u*.7,h=u*1.3;k.cok([[x-u*.26,y],[x-u*.30+e*.6,y-h*.62],[x-u*.17+e*.75,y-h*.72],[x-u*.2+e,y-h*.92],[x+e*1.05,y-h],[x+u*.19+e,y-h*.9],[x+u*.15+e*.75,y-h*.72],[x+u*.30+e*.6,y-h*.6],[x+u*.25,y]],1)},
 ocak(k,x,y,u,s){// sönmüş ocak: isli taşlar, devrik sacayağı
  for(let i=0;i<6;i++){const a=x+(i-2.5)*u*.34,q=u*(.17+.10*hash(i,s,2));k.cok([[a-q,y],[a-q*.8,y-q*1.2],[a,y-q*1.6],[a+q*.8,y-q*1.1],[a+q,y]],1)}for(const e of[-.5,.05,.55])k.ciz(x+e*u,y-u*.1,x+u*.12,y-u*1.25,u*.07,u*.05,1)}};
function koyKalinti(t,ot,L,ust,Q){for(const[ad,x,y,b,s]of Q){const[p,z]=KAT(y),u=147/z*b,h=pus(p),k=new Kagit(Math.ceil(u*12)|0,Math.ceil(u*4)|0);KL[ad](k,k.w/2,k.h-3,u,s);const P=(c,g=1)=>karis(c,C.pus,kis(h*g)),X0=Math.round(x-k.w/2),Y0=Math.round(y-ust-k.h+3);
  // bize doğru uzayan gölge
  const tm=new T(k.w,k.h);for(let i=0;i<k.w;i++)for(let j=0;j<k.h;j++)if(k.o(i,j)){const d=(k.h-3-j)*.34;for(let e=0;e<1;e++){const X=mod(X0+i-(k.h-3-j)*.22|0,L),Y=y-ust+d|0,q=t.i(X,Y);if(q>=0&&t.d[q+3]&&!t.d[q+3+0]===false){t.koy(X,Y,P(C.golge),.10)}}}
  k.boya(tm,0,0,{1:{r:[P(C.silu,.74)],uc:P(C.siluUc,.75)},2:{r:C.kul.slice(0,5).map(c=>P(c)),uc:C.is?P(C.kul[4]):P(C.siluUc,.6)}},{yon:[0,-1],kal:u>24?2:1,ek:(c,i,j)=>karis(c,P(C.kul[3]),.55*kis((j-(k.h-3)+u*.5)/(u*.5)))});
  for(let j=0;j<k.h;j++)for(let i=0;i<k.w;i++){const q=(j*k.w+i)*4;if(tm.d[q+3]){const X=mod(X0+i,L);t.koy(X,Y0+j,[tm.d[q],tm.d[q+1],tm.d[q+2]]);const o=ot.i(X,Y0+j);if(o>=0&&j<k.h-3-u*.16)ot.d[o+3]=0}}}}
if(!ne||ne==='uzak'){const L=2880,o=ova({ad:'plain_far',L,ust:604,y1:712,tohum:11,ada:C.is?.565:.60});koyKalinti(o.t,o.ot,L,604,[['kurgan',420,640,1.25,1],['balbal',560,643,1.1,2],['iskelet',905,640,1.15,3],['cadir',990,644,1.05,4],['kurgan',1530,636,1.2,5],['kagni',1880,646,1.0,6],['cadir',1985,641,1.15,7],['kurgan',2440,639,1.35,8],['balbal',2590,642,1.1,9],['balbal',2640,645,1.0,10],['yigin',220,668,1.2,11],['yigin',1240,662,1.2,12],['yigin',1700,672,1.1,13],['yigin',2240,664,1.2,14],['yigin',2760,670,1.1,15]]);birles(o.t,o.ot);Y('plain_far',o.t);console.log('uzak',o.say,Date.now()-z0)}
if(!ne||ne==='orta'){const L=3840,o=ova({ad:'plain_mid',L,ust:640,y1:1006,kenar:650,tohum:23,ada:C.is?.545:.585});koyKalinti(o.t,o.ot,L,640,[['cadir',470,704,1.0,2],['ocak',700,716,1.0,3],['kagni',1330,712,1.0,4],['iskelet',1960,700,1.0,5],['balbal',2230,712,1.1,6],['cadir',2760,708,1.0,7],['kurgan',3350,698,1.1,8],['yigin',980,742,.8,21],['yigin',1120,792,.75,22],['yigin',250,842,.7,23],['yigin',1700,770,.8,24],['yigin',2120,836,.7,25],['yigin',2480,752,.8,26],['yigin',2950,822,.75,27],['yigin',3560,776,.8,28],['yigin',3130,912,.6,29],['yigin',1480,900,.6,30]]);Y('plain_mid',o.t);
 // eğilen ucun dışındaki boş piksel de doğru boyu okusun diye harita yana 5 piksel yayılır
 const H=o.t.h,b2=new T(L,H);for(let y=0;y<H;y++)for(let x=0;x<L;x++){let m=0;for(let k=-5;k<6;k++){const i=(y*L+mod(x+k,L))*4;if(o.boy.d[i+3]&&o.boy.d[i]>m)m=o.boy.d[i]}b2.koy(x,y,[m,m,m])}Y('plain_grass',o.ot);Y('plain_grass_height',b2);console.log('orta',o.say,Date.now()-z0)}
if(!ne||ne==='tepe'){const L=2880,H=130,t=new T(L,H),{N}=karo(L,0);for(const[b,a,s,q]of[[58,44,1,.70],[82,34,5,.36]])for(let x=0;x<L;x++){const y0=b-(N(x,s,900,9,31)-.35)*a-(N(x,s,300,9,32)-.5)*9;for(let y=Math.max(0,y0|0);y<H;y++){const d=y-y0;if(d<0)continue;const v=.55+(N(x+y*1.2,s*50+y,260,30,33)-.5)*.9-d*.004;t.koy(x,y,karis(d<1.6?C.tepeUc:ton(C.tepe,v,x,y,.5),C.pus,kis(q*.55+d/(H-y0)*.55)))}}Y('hills',t)
 // ufukta iki üç ince duman: dipte dar, yukarıda rüzgârla sağa yatıp dağılır
 const D=new T(L,420);for(const[x0,b,g,s]of[[330,350,1,3],[1090,270,.75,5],[2020,380,1.05,8]])for(let j=0;j<b;j++){const u=j/b,y=419-j,cx=x0+u*u*150*g+Math.sin(u*8+s)*10*u,w=(2.2+u*17)*g;for(let i=-w;i<=w;i++){const e=1-(i/w)**2,a=e*.62*Math.pow(1-u,.75)*(.5+.8*N(i*2+j*.4,j,16,30,s)),q=Math.round((a+(by(cx+i|0,y)-.5)*.10)*8)/8;if(q>0)D.koy(mod(cx+i|0,L),y,i<-w*.2?C.dumanIsik:C.duman,Math.min(.7,q))}}Y('ufuk_duman',D)}
