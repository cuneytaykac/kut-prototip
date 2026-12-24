// node katman.js [gok bulut perde dag tepe uzak orta] : gök, bulut, kül perdesi, demir dağ, tepeler, ova şeritleri. 1 piksel = 1080p'de 1 piksel.
const O=require('./ortak.js'),{noise,fbm,rng,kis,sm,karis,R,by,mal,mlz,boya,MZ:M,D,A,Tuval,pnoise,karo,mod,UF,GY,defter,hash}=O;
const Y=O.ayar(),S=Y.S,UST=140;// UST: göğün üstüne eklenen pay; zemini alçak odada gök yetsin
const isler={
gok(){const[d,o]=Y.gok,W=1920,H=1200,gF=karo(1920,1200).F,t=new Tuval(W,H),n=o.n,u=UF,L=[];for(let i=0;i<n;i++){const q=i/(n-1)*u;let k=0;while(k<d.length-2&&q>d[k+1][0])k++;L.push(karis(d[k][1],d[k+1][1],kis((q-d[k][0])/(d[k+1][0]-d[k][0]))))}
 // üst pay: en üst tondan biraz koyuya iner
 for(let k=1;k<=4;k++)L.unshift(karis(L[0],'#3a4f66',.22));const ps=R(S.pus);
 for(let y=0;y<H;y++)for(let x=0;x<W;x++){const yg=y-UST;if(yg>u+60){t.koy(x,y,ps);continue}const yy=yg+(gF(x,y,640,150,o.s,3)-.5)*o.oyna*2*(1-.5*Math.max(0,yg)/u);t.koy(x,y,L[kis(Math.floor(yy/u*(n-1)+by(x,y)*.95)+4,0,L.length-1)])}t.yaz('1_gok.png');
 // güneş: yuvarlak ve çevresindeki ışık; dağla birlikte kayar ki yarığın içinde kalsın
 const g=new Tuval(1500,1000),cx=750,cy=560,is=R(o.isik),r=Math.round(S.dagS*.265);for(let y=0;y<1000;y++)for(let x=0;x<1500;x++){const a=Math.hypot((x-cx)/o.yay[0],(y-cy)/o.yay[1]),q=kis(Math.floor(o.guc*Math.exp(-a*1.25)*10+by(x,y)*.9*kis(2.9-a)),0,10)/10;if(q>0)g.ort(x,y,is,q)}
 for(let j=-r-14;j<=r+14;j++)for(let i=-r-14;i<=r+14;i++){const e=Math.hypot(i,j)+(noise(i/8,j/8,3)-.5)*1.6;if(e<r)g.koy(cx+i,cy+j,R(e>r-3?'#fbeebb':j+i*.4>18+(by(i+99,j+99)-.5)*10?'#f0dc9e':'#f7e8b2'));else if(e<r+12)g.orts(cx+i,cy+j,is,(1-(e-r)/12)*.6,4)}
 g.yaz('2_gunes.png');defter('gok',{dosya:'1_gok.png',boy:[W,H],ufuk_y:UF+UST});defter('gunes',{dosya:'2_gunes.png',boy:[1500,1000],merkez:[cx,cy],ufuk_y:cy+UF-S.gy,dag_merkezine_gore_x:S.gx-S.dagX})},
bulut(){const BK=require(A+'bulut_kay.js')(O);// kur(): v2'de beğenilen bulut; burada dikişsiz şeride basılır
 const bas=(t,b,m,cx,cy,e,n)=>{for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++){const k=j*b.w+i,c=b.b[k];if(!c||b.G[k]<=0)continue;const X=b.OX+i-960,Y=b.OY+j-540;const x=cx+X,y=Math.round(cy+Y+e*X);if(b.G[k]>=1)t.koy(x,y,m[c-1]);else t.orts(x,y,m[c-1],b.G[k],n)}};
 // üst küme: x, y (onaylı sahnedeki göğe göre), en, boy, eğim, tohum, topak. İlk ikisi onaylı sahnenin kendisi
 const L=3840,H=460,t=new Tuval(L,H,L),US=[[386,296,1500,270,.05,91,150],[1786,232,1180,210,-.06,41,140],[2560,330,760,150,.03,63,110],[3270,250,1120,215,-.04,29,140]];
 for(const[x,y,w,h,e,s,n]of US)bas(t,BK.kur({w,h,s,n,m:Y.mt,gx:960+(x<1226?420:x<2000?-260:120),gy:540-h*.9}),Y.mt,x,y+UST*.0+20,e,3);t.yaz('3_bulut_ust.png');defter('bulut_ust',{dosya:'3_bulut_ust.png',boy:[L,H],ufuk_y:UF+20,doner:L});
 // ufuktaki kümeler
 const mb=Y.ufuk[0].m,L2=2880,H2=330,u=new Tuval(L2,H2,L2),dy=H2-40-UF,UK=[[S.dagX+470,UF-10,1000,170,41,120],[S.dagX-640,UF-6,760,110,47,90],[2300,UF-8,820,132,59,100],[2790,UF-4,560,84,33,80],[60,UF-5,520,92,71,80]];
 for(const[x,y,w,h,s,n]of UK)bas(u,BK.kur({w,h,s,n,m:mb,gx:960+(x<1226?300:x<1800?-300:-200),gy:540-60,erit:.45,kb:[.1,.26],ufuk:true}),mb,x,y+dy,0,7);u.yaz('4_bulut_ufuk.png');defter('bulut_ufuk',{dosya:'4_bulut_ufuk.png',boy:[L2,H2],ufuk_y:H2-40,doner:L2})},
perde(){const L=3840,H=690,t=new Tuval(L,H,L),P=[['#566e78',1346,1986,120,690,.5,.34,5],['#647a7e',770,1190,60,674,.44,.36,9],['#5c7480',-160,300,90,684,.42,.3,13],['#5f7680',2380,2860,100,688,.42,.33,21],['#586f7a',3040,3520,90,686,.46,.35,27]];
 for(const[c0,x0,x1,y0,y1,guc,eg,s]of P){const c=R(c0);for(let y=y0;y<y1;y++)for(let x=x0-300;x<x1+4;x++){const u=x+(y-y0)*eg,q=(u-x0)/(x1-x0);if(q<0||q>1)continue;const f=noise(u/64,y/520,s)*.6+noise(u/23,y/300,s+3)*.4,v=(f-.34)*2.1*Math.sin(q*Math.PI)**.6*Math.min(1,(y-y0)/60)*Math.min(1,(y1-y)/150);if(v>0)t.orts(x,y,c,Math.min(1,v)*guc,7)}}
 t.yaz('5_kul_perdesi.png');defter('kul_perdesi',{dosya:'5_kul_perdesi.png',boy:[L,H],ufuk_y:UF,doner:L})},
dag(){const{dag}=require(A+'dag.js'),s=S.dagS,ps=R(S.pus);
 const mz={[M.DEMIR]:mlz(['#101f2c','#172b3a','#21394a','#2f4a59','#415c66'],['#4b6060','#7a7757','#ae985a','#e2c983'],'#f8e4a4'),[M.SUS]:mlz(['#57644f','#8c8456','#bfa662'],['#d6bd74','#eed691','#fbedb8'],'#fdf2c4'),[M.IS]:mlz(['#182b30','#254042','#38534f','#51695c'],['#6b7052','#a08f58','#d8bd70','#f8e4a2'],'#fbecb4')};
 // sönük hâlde yarığın iç duvarı da demir renginde kalır
 const mzS={...mz,[M.SUS]:mlz(['#1d3138','#2c4448','#40584f'],['#55694f','#6f7a54','#8e8c5c'],'#a39c66'),[M.IS]:mlz(['#14252c','#1f363b','#2e4747','#3f584f'],['#4b5f4f','#66704f','#87825a','#a89a66'],'#b8a86e')};
 const ciz=yanik=>{const m=dag(s),b=boya(m,{L:[.04,.5,-.55],mlz:yanik?mz:mzS,rim:1,rimEsik:s*.05,gur:.3,golge:120,ort:.34,dg:.62,dolgu:[-.55,.45,.35],lamba:yanik?[{x:m.ic.orta[0],y:m.ic.orta[1],z:.13*s,r:.24*s,g:1.05},{x:m.ic.ust[0],y:m.ic.ust[1],z:.1*s,r:.18*s,g:1.2}]:[],aoR:[2,s*.03,s*.07],tx:S.dagX-m.ox|0});
  const t=new Tuval(1920,1080);t.res(b,S.dagX,UF+4);for(let y=UF-s*.55|0;y<UF+8;y++)for(let x=S.dagX-s*1.3|0;x<S.dagX+s*1.3;x++)t.kars(x,y,ps,Math.pow(kis((y-(UF-s*.5))/(s*.5)),1.5)*.52+.03,8);return t};
 const ya=ciz(1),so=ciz(0),[x0,y0,x1,y1]=ya.kutu(),w=x1-x0,h=y1-y0;so.kes(x0,y0,w,h).yaz('6_dag.png');
 const f=new Tuval(1920,1080);for(let i=0;i<f.d.length;i+=4)if(ya.d[i+3]&&(ya.d[i]!=so.d[i]||ya.d[i+1]!=so.d[i+1]||ya.d[i+2]!=so.d[i+2]))for(let k=0;k<4;k++)f.d[i+k]=ya.d[i+k];f.kes(x0,y0,w,h).yaz('6_dag_yarik_isigi.png');
 // sönükken yarığı dolduran donuk pus: iki yanı demirle çevrili boş pikseller
 const v=new Tuval(1920,1080),pc=R('#40555c');for(let y=UF-s*.86|0;y<UF+2;y++){const D1=x=>ya.d[(y*1920+x)*4+3]>0;let a=S.dagX;while(a>S.dagX-s*.3&&!D1(a-1))a--;let b=S.dagX;while(b<S.dagX+s*.3&&!D1(b))b++;if(D1(S.dagX)||a<=S.dagX-s*.3||b>=S.dagX+s*.3)continue;const q=kis((y-(UF-s*.86))/(s*.42));for(let x=a;x<b;x++)v.orts(x,y,pc,sm(q)*.86,6)}
 v.kes(x0,y0,w,h).yaz('6_dag_yarik_sonuk.png');
 // hale: ışık yanınca dağın önüne vuran sıcak bulut
 const g=new Tuval(560,520),cx=280,cy=300,c=R('#ffdc8c');for(let y=0;y<520;y++)for(let x=0;x<560;x++){const a=Math.hypot((x-cx)/(s*.62),(y-cy)/(s*.80));if(a<2.0)g.orts(x,y,c,.80*Math.exp(-a*1.7)*(1-a/2.0),12)}g.yaz('6_dag_hale.png');
 {const ow=1700,oh=250,t=new Tuval(ow,oh),c=R('#ffe08e');for(let y=0;y<oh;y++)for(let x=0;x<ow;x++){const p=y/(GY-UF),a=.34*Math.exp(-Math.abs(x-ow/2)/(230+300*p))*(1-kis(p/1.3))*kis(y/5)*kis((oh-y)/60)*kis((ow/2-Math.abs(x-ow/2))/160);t.orts(x,y,c,a,10)}t.yaz('6_ova_isigi.png');defter('ova_isigi',{dosya:'6_ova_isigi.png',boy:[ow,oh],merkez_x:ow/2,ufuk_y:-4})}
 defter('dag',{dosya:'6_dag.png',isik:'6_dag_yarik_isigi.png',sonuk:'6_dag_yarik_sonuk.png',hale:'6_dag_hale.png',boy:[w,h],merkez_x:S.dagX-x0,ufuk_y:UF-y0,hale_merkez:[cx,cy],hale_merkezi_ufuktan_yukari:Math.round(.36*s),onayli_sahnede_x:S.dagX});
 if(process.argv.includes('--sina')){const K=Y.Du.yap('h2','bozkir').dag;let n=0;for(let i=0;i<ya.d.length;i++)if(ya.d[i]!=K.d[i])n++;console.log('onaylı dağdan ayrılan değer:',n)}},
// alçak tepeler: iki sıra, çok uzak
tepe(){const L=2880,H=130,dip=H-14,t=new Tuval(L,H,L),{N,F}=karo(L,512),ps=R(S.pus);const kg=(c,r,h,x)=>{let q=mod(x-c+L/2,L)-L/2;q/=r;return Math.abs(q)>=1?0:h*Math.pow(Math.cos(q*1.5708),1.4)},dal=(x,a,p1,g1,p2,g2)=>(N(x,a,p1,512,a)-.5)*g1+(N(x,a,p2,512,a+7)-.5)*g2;
 const sira=(f,m,rim,pg,s,dp)=>{m=m.map(R);rim=R(rim);const n=m.length;for(let x=0;x<L;x++){const h=f(x);if(h<=0)continue;const y0=Math.ceil(dp-h);for(let y=y0;y<dp+6;y++){const d=y-y0;t.koy(x,y,m[kis(Math.floor((.55+(F(x,y+x*1024/L,90,22,s,3)-.5)*.7-d/h*.12)*n+((by(x,y)-.5)*.5+(N(x,y,4.2,2.6,5)-.5))*.35),0,n-1)]);if(d<1&&N(x,1,17,512,s)+N(x,2,4,512,s)*.4>.95)t.koy(x,y,karis(m[n-1],rim,.45));t.kars(x,y,ps,kis((d-h*.2)/(h*.9))*pg,6)}}};
 sira(x=>10+dal(x,3,420,14,130,5)+kg(660,430,40,x)+kg(1850,470,46,x)+kg(2640,360,28,x),['#9b9d86','#b6ab7e','#d0bc80'],'#f3e0a4',.7,2,dip-4);
 sira(x=>6+dal(x,5,300,10,90,4)+kg(300,390,42,x)+kg(900,260,20,x)+kg(1650,310,30,x)+kg(2350,330,34,x),['#687f84','#878c78','#ad9e6e'],'#ecd592',.62,4,dip);
 t.yaz('7_tepeler.png');defter('tepeler',{dosya:'7_tepeler.png',boy:[L,H],ufuk_y:dip-12,doner:L})},
uzak(){if(process.env.KUT_OVA!='v1')return require('./bozkir.js')({ad:'8_uzak_ova',L:2880,y0:UF+4,y1:796,ust:UF+4,tohum:1,kul:.59,S,sayi:18});ova({ad:'8_uzak_ova',L:2880,y0:UF+4,y1:796,ust:UF+4,tohum:1,kul:.545,isim:'uzak_ova'})},
orta(){if(process.env.KUT_OVA!='v1')return require('./bozkir.js')({ad:'9_orta_ova',L:3840,y0:771,y1:1090,ust:724,tohum:31,kul:.60,kenar:1,S,sayi:26});ova({ad:'9_orta_ova',L:3840,y0:742,y1:1090,ust:724,tohum:31,kul:.555,isim:'orta_ova',kenar:1})}};
// ---- dönen ova. Gürültü (x, ln Z) düzleminde kurulur: uzağa doğru öbekler küçülür ama bir noktaya toplanmaz, bu yüzden şerit kayarken bozulmaz ve yana döner
function ova({ad,isim,L,y0,y1,ust,tohum,kul,kenar}){const H=y1-ust,t=new Tuval(L,H,L),ot=new Tuval(L,H,L),boy=new Tuval(L,H,L),mo=S.ovaOt.map(R),mk=S.ovaKul.map(R),ps=R(S.pus),is=R(S.ovaIs),n=mo.length,nk=mk.length,{N,F}=karo(L,1024);
 const Zs=y=>{const p=(y-UF)/(GY-UF),z=1/(Math.max(p,.004)*.93+.07);return[p,z,z*150]};
 const P0=L==3840?3:2;
 const alan=(sx,sz,s,o)=>{const kat=Array.from({length:14},(_,j)=>P0*2**j);return(x,z,lnZ)=>{const w=sx/z,tt=Math.max(.02,Math.log2(L/w/P0));let top=0,tp=0;for(let j=Math.max(0,Math.ceil(tt-1));j<=tt+o&&j<14;j++){const i=j-tt,a=i<0?.5*sm(i+1):.5*Math.pow(.5,i)*(i>o-1?o-i:1);if(a<=0)continue;const P=kat[j];top+=a*pnoise(x*P/L,150*sx/(sz*L)*P*lnZ,s+j*17,P);tp+=a}return top/tp}};
 const fa=alan(620,58,tohum,5),fb=alan(420,46,tohum+209,4),fk=alan(210,24,tohum+417,4),fd=alan(64,6,tohum+663,2);
 const kn=x=>kenar?y0+Math.round((N(x,1,520,1024,81)-.5)*16+(N(x,2,120,1024,82)-.5)*9+(N(x,3,28,1024,83)-.5)*5):y0;// orta ovanın üst sınırı: düz çizgi değil, alçak bir sırt
 const yama=[];for(let y=y0-14;y<y1;y++){const[p,z,Z]=Zs(y),lz=Math.log(Z),sat=new Float32Array(L);yama[y]=sat;const g0=Math.min(p,1.15);for(let x=0;x<L;x++){const a=fa(x,z,lz);sat[x]=a-kul;if(y<kn(x))continue;const b=fb(x,z,lz),k=fk(x,z,lz);
   const isk=.10-.10*g0-(F(x,y,420,60,71+tohum,2)>.585?.17:0);let v=.52+(b-.5)*.95+isk;const g=a-kul+(N(x,y,11,3.2,s1(61))-.5)*.055+(N(x,y,3.3,1.7,s1(62))-.5)*.03;let c;const bs=(v,m)=>kis(Math.floor(v*m+((by(x,y)-.5)*.5+(noise(x/4.2,y/2.6,5)-.5))*.4),0,m-1);
   if(g>0){v=.50+(k-.5)*1.05+kis(g*7)*.20+isk+(fd(x,z,lz)-.5)*.95+(N(x,y,26,4.5,s1(65))-.5)*.34;c=mk[bs(v,nk)];if(k>.60)c=karis(c,is,k>.66?.34:.20);else if(N(x,y,3.1,1.8,s1(64))>.84-.05*Math.min(1,p)&&p>.12)c=karis(c,is,.38);if(N(x,y,15,3.4,s1(66))>.80&&p>.2)c=karis(c,mo[3],.42)}else c=mo[bs(v-(g>-.014?.22:0),n)];
   t.koy(x,y-ust,c);const h=Math.pow(1-kis(p/.62),1.7)*S.pusG;if(h>0)t.kars(x,y-ust,ps,h,7);if(kenar){const d=y-kn(x);if(d<2)t.kars(x,y-ust,R('#f0d890'),.5,4)}}}
 // ot öbekleri uzaktan yakına; ayrı katmana. boy: pikselin dibe uzaklığı (rüzgâr bununla eğer)
 const mt=S.ot.map(R),r=rng(tohum+40);let say=0;const kay={koy(x,y,c){ot.koy(x,y,c);const i=boy.ix(x,y);if(i>=0){const q=kis((kay.y-y)*8,0,255);boy.d[i]=boy.d[i+1]=boy.d[i+2]=q;boy.d[i+3]=255}}};
 for(let y=y0+(kenar?-1:3);y<y1+16;){const[p]=Zs(y),h=(2.5+Math.min(p,1.25)*21)*(kenar?r(.9,1.45):1),pq=Math.pow(1-kis(p/.8),1.3)*Math.min(1,S.pusG*1.1),mp=pq>.03?mt.map(c=>karis(c,ps,Math.round(pq*8)/8)):mt,rm=pq>.03?karis(S.otUc,ps,Math.round(pq*8)/8):R(S.otUc),sat=yama[Math.min(y|0,y1-1)],z=Zs(y)[1];
  for(let x=r(0,10);x<L;x+=h*r(.55,1.7)){const q=sat[x|0],yg=N(x,y,150/z,26/z+7,3+tohum)*.65+N(x,y,44/z,12/z+4,9+tohum)*.35;if(q>.004||yg<.50||y<kn(x|0)-2)continue;// dövüşün arkası sakin kalsın: yakında ot kısa ve seyrek
   const sk=1-.42*kis((p-.35)*3);if(p>.5&&hash(x|0,y|0,3)<.20)continue;kay.y=y-ust;D.obek(kay,x,y-ust+r(-2,2),h*r(.5,1.0),h*r(.6,1.15)*sk,S.yel,mp,(x*3+y*7)|0,rm);say++}y+=1.5+Math.min(p,1.2)*7}
 function s1(q){return q+tohum}
 if(!kenar){for(let i=0;i<ot.d.length;i+=4)if(ot.d[i+3])for(let k=0;k<4;k++)t.d[i+k]=ot.d[i+k]}else{/* boy haritası yana 5 piksel yayılır: eğilen uç kendi dışındaki boş pikselde de doğru boyu okur */const b2=new Uint8Array(L*H);for(let y=0;y<H;y++)for(let x=0;x<L;x++){let m=0;for(let k=-5;k<6;k++){const i=(y*L+mod(x+k,L))*4;if(boy.d[i+3]&&boy.d[i]>m)m=boy.d[i]}b2[y*L+x]=m}for(let i=0;i<b2.length;i++){boy.d[i*4]=boy.d[i*4+1]=boy.d[i*4+2]=b2[i];boy.d[i*4+3]=255}ot.yaz(ad+'_ot.png');boy.yaz(ad+'_ot_boy.png')}t.yaz(ad+'.png');console.log(isim,'ot',say);
 defter(isim,{dosya:ad+'.png',...(kenar?{ot:ad+'_ot.png',ot_boy:ad+'_ot_boy.png'}:{}),boy:[L,H],ufuk_y:UF-ust,zemin_y:GY-ust,doner:L})}
const is=process.argv.slice(2).filter(q=>isler[q]);for(const k of is.length?is:Object.keys(isler)){const z=Date.now();isler[k]();console.log(k,Date.now()-z,'ms')}
