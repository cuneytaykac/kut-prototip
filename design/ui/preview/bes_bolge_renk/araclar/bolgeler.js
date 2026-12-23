// Beş bölgenin küçük renk kareleri. Kül Bozkırı var olan sahneden (duraklar.js) alınır; öteki dördü aynı çizim takımıyla burada kurulur.
// node bolgeler.js <klasör> [kare adları] ; kareler: h1 h2 orman irmak yurt_bal yurt_mor saray
// Her kare 1920x1080 çizilir. Yanına <ad>_arka.png (karaktersiz) ve <ad>_maske.png (kırmızı çırak, yeşil Körmös, mavi domuz) yazılır: ölçüm için.
const path=require('path'),fs=require('fs'),A=path.join(__dirname,'../../kul_bozkiri/araclar/');
const Q=require(A+'hacim.js'),D=require(A+'doga.js'),Du=require(A+'duraklar.js'),N=require(A+'oba.js'),{dag}=require(A+'dag.js'),KB=require(A+'bulut_kay.js')(Q);
const{noise,fbm,hash,rng,kis,sm,dalga,by,karis,R,W,H,Hacim,boya,MZ:M,mal,mlz,puslaM}=Q,{GY,UF,Kat}=D;const PI=Math.PI;
// ---------------------------------------------------------------- renk çevirme: açıklık kalır, renk bölgenin eğrisinden okunur
const l1=v=>(v/=255)<=.04045?v/12.92:((v+.055)/1.055)**2.4,l2=v=>Math.round(255*kis(v<=.0031308?v*12.92:1.055*v**(1/2.4)-.055));
const lab=c=>{const r=l1(c[0]),g=l1(c[1]),b=l1(c[2]),l=Math.cbrt(.4122*r+.5363*g+.0515*b),m=Math.cbrt(.2119*r+.6807*g+.1074*b),s=Math.cbrt(.0883*r+.2817*g+.63*b);return[.2105*l+.7936*m-.0041*s,1.978*l-2.4286*m+.4506*s,.0259*l+.7828*m-.8087*s]};
const rgb=q=>{const l=(q[0]+.3963*q[1]+.2158*q[2])**3,m=(q[0]-.1056*q[1]-.0639*q[2])**3,s=(q[0]-.0895*q[1]-1.2915*q[2])**3;return[l2(4.0767*l-3.3077*m+.231*s),l2(-1.2685*l+2.6098*m-.3413*s),l2(-.0042*l-.7034*m+1.7076*s)]};
const egri=L=>{const P=L.map(c=>lab(R(c))).sort((a,b)=>a[0]-b[0]);return(c,k=0)=>{const q=lab(R(c)),l=q[0]*(1-k)+k*P[P.length-1][0];let i=0;while(i<P.length-2&&l>P[i+1][0])i++;const a=P[i],b=P[i+1],t=kis((l-a[0])/(b[0]-a[0]||1));return rgb([l,a[1]+(b[1]-a[1])*t+q[1]*.06,a[2]+(b[2]-a[2])*t+q[2]*.06])}};
const HV=require(A+'hava.js');
const TEMEL={ovaOt:['#4d3b5e','#674c69','#855e70','#a87672','#cf9676','#efba85'],ovaKul:['#4e3f54','#64505f','#7d646b','#987a75','#b8927f'],ot:['#3a2c50','#543d60','#775468','#a2706c','#d09672'],kulYigin:['#3a2f4c','#524257','#6b5662','#866b6e','#a8857a'],on:['#130f24','#1c1631','#2a203f','#3d2d4e']};
function ayar(p){const g=egri(p.golge),i=egri(p.isik),t=egri([...p.golge,...p.isik.slice(1)]),S={yon:0,yel:.4,ortamG:.26,kenarG:.8,golgeX:.2,golgeKy:.42,isikZ:-.1,isikY:.52,dolgu:[-.45,.65,.5],yerIsik:1.05,pusG:.8,...p};
 S.mz={};for(const[k,m]of Object.entries(HV.H1.mz))S.mz[k]={g:m.g.map(c=>g(c)),i:m.i.map(c=>i(c)),k:R(p.kenar),c:g(m.c)};for(const k in TEMEL)S[k]=p[k]||TEMEL[k].map(c=>t(c));
 S.otUc=p.otUc||p.kenar;S.kulUc=p.kulUc||p.kenar;S.onUc=p.onUc||S.ot[3];S.kisiUc=p.kisiUc||p.kenar;S.golgeC=p.golgeC||p.golge[1];S.ovaIs=p.ovaIs||p.golge[1];return S}
// ---------------------------------------------------------------- karakterler
const KH=A+'kare_hareket/',CI=Q.pngOku(KH+'cirak_idle.png'),KO=Q.pngOku(KH+'kormos_idle.png'),KG=Q.pngOku(KH+'kormos_idle_goz.png'),KJ=JSON.parse(fs.readFileSync(KH+'kareler.json'));
// Kül Domuzu: oyundaki gövde sayfasının ilk karesi (demir yüz üstünde, göz ışığı kapalı), oyundaki gibi yarıya iner (0,125 x 4)
const DO=(()=>{const im=Q.pngOku(path.join(__dirname,'../../../../../assets/character/domuz/body.png')),w=252,h=176,d=new Uint8Array(w*h*4);for(let y=0;y<h;y++)for(let x=0;x<w;x++){let a=0,c=[0,0,0];for(let j=0;j<2;j++)for(let i=0;i<2;i++){const s=((y*2+j)*im.w+x*2+i)*4,q=im.d[s+3];a+=q;for(let k=0;k<3;k++)c[k]+=im.d[s+k]*q}const s=(y*w+x)*4;d[s+3]=a/4;if(a)for(let k=0;k<3;k++)d[s+k]=c[k]/a}return{w,h,d,m:{w,h,ox:115,oy:171.5}}})();
function karele(t,im,k,m,fx,S,yon,ms,no){const X0=Math.round(fx-m.ox),Y0=Math.round(GY+1-m.oy),al=(x,y)=>x<0||y<0||x>=m.w||y>=m.h?0:im.d[(y*im.w+k*m.w+x)*4+3],tn=R(S.ortam),rc=R(S.kisiUc);
 for(let y=0;y<m.h;y++)for(let x=0;x<m.w;x++){const s=(y*im.w+k*m.w+x)*4,a=im.d[s+3]/255;if(a<.02)continue;let c=[im.d[s],im.d[s+1],im.d[s+2]];const L=(c[0]*.3+c[1]*.59+c[2]*.11)/255;c=c.map((v,q)=>v*(1-S.ortamG)+S.ortamG*(v*.45+tn[q]*(.10+.64*L)));
  if(a>.6&&al(x+yon,y-1)<90)c=c.map((v,q)=>v+(rc[q]-v)*S.kenarG);else if(a>.6&&al(x+yon*2,y-2)<90)c=c.map((v,q)=>v+(rc[q]-v)*S.kenarG*.38);t.ort(x+X0,y+Y0,c,a);if(a>.5)ms.koy(x+X0,y+Y0,no)}}
function kisiler(S,yer){const t=new Kat(),ms=new Kat(),gl=(x,w)=>{for(let j=-2;j<9;j++)for(let i=-w*1.2;i<w*1.2;i++){const q=Math.hypot(i/w/1.1,(j-2)/7);if(q<1)t.orts(x+i|0,GY+j,R(S.mz[M.KUL].g[0]),.8*(1-q*q),4)}},yo=x=>S.kisiYon||(x<S.gx?1:-1);const[c,d,k]=yer;gl(c,34);if(d)gl(d+10,92);if(k)gl(k,56);
 if(k){const m=KJ.kormos,X0=Math.round(k-m.ox),Y0=Math.round(GY+1-m.oy);karele(t,KO,3,m,k,S,yo(k),ms,[0,255,0]);const E=[];let sx=0,sy=0;for(let y=0;y<m.h;y++)for(let x=0;x<m.w;x++){const a=KG.d[(y*KG.w+3*m.w+x)*4+3];if(a>110){E.push([x+X0,y+Y0,a>205?'#d6fffa':'#6ff2e6']);sx+=x+X0;sy+=y+Y0}}
  for(let j=-8;j<=8;j++)for(let i=-12;i<=12;i++){const q=Math.hypot(i/1.4,j);if(q<8)t.orts(sx/E.length+i|0,sy/E.length+j|0,R('#35d8ca'),(1-q/8)*.42,4)}for(const[a,b,r]of E)t.koy(a,b,R(r))}
 if(d)karele(t,DO,0,DO.m,d,S,yo(d),ms,[0,0,255]);karele(t,CI,0,KJ.idle,c,S,yo(c),ms,[255,0,0]);return{t,ms}}
// ---------------------------------------------------------------- ortak parçalar
// bulut: kayan sürümün bulutu (kullanıcının beğendiği), durağan basılır
function bulut(t,o){const b=KB.kur(o),e=o.eg||0;for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++){const k=j*b.w+i,g=b.G[k];if(!g||!b.b[k])continue;const X=b.OX+i,Y=Math.round(b.OY+j+e*(X-o.x));if(g>=1)t.koy(X,Y,o.m[b.b[k]-1]);else t.kars(X,Y,o.m[b.b[k]-1],g,7)}}
// yatay pus: ağır, kenarı parça parça sis bandı
function sis(t,{y,h,c,guc=.8,s=1,ust=.5,x0=0,x1=W}){c=R(c);for(let j=y-h|0;j<y+h;j++)for(let x=x0;x<x1;x++){const k=kis(Math.min(x-x0,x1-x)/160+(x0<=0&&x<W/2||x1>=W&&x>W/2?1:0)),u=(j-y)/h+(fbm(x/260,j/40,s,3)-.5)*1.1,v=(u<0?1+u/ust*.5:1-u)*k;if(v>0)t.orts(x,j,c,Math.min(1,v*1.25)*guc,7)}}
const kondur=(t,b,x,y,cevir)=>t.res(b,x,y,cevir);
function halo(t,x,y,r,c,g,n=6){c=R(c);for(let j=-r;j<=r;j++)for(let i=-r;i<=r;i++){const q=Math.hypot(i,j)/r;if(q<1)t.orts(x+i|0,y+j|0,c,g*(1-q)**1.7,n)}}
function zeminKur(K,S,{ot=1,tas=90}={}){const Y=D.yer(S,S);if(S.cuk)D.cukur(K.zemin,S,...S.cuk);K.zemin.res(Y.b,0,Y.b.oy+Y.y0);const ustu=x=>{let u=9999;S.parca.forEach(([a,b],i)=>{if(x>=a&&x<=b)u=Math.min(u,Y.ust[i](x))});return u},t=K.zemin,r=rng(S.tohum||9);S.ustu=ustu;
 D.serpinti(t,S,x=>GY+dalga(x,40+S.parca.findIndex(q=>q[2]==GY&&x>=q[0]&&x<=q[1])*7,110,2.4,17,1.1),r,tas,{atla:S.cuk||S.ac?[S.cuk||S.ac]:[]});
 if(ot)for(let x=4;x<W;x+=r(12,44)/ot){const y=ustu(x);if(y>2000)continue;const sk=x>S.sakin[0]&&x<S.sakin[1]&&y>800;if(noise(x/90,1,88)<(sk?.52:.34))continue;D.tutam(t,x,y+3,sk?r(7,13):r(14,30),S.yel*.8,S.ot,x|0,{n:sk?7:12,rim:S.otUc,kal:sk?2:2.5,en:.7,az:.3})}}
function onOt(K,S,L){const r=rng(5);for(const[a,b,h]of L)for(let x=a;x<b;x+=r(15,34)){const q=Math.min(1,Math.min(x-a+50,b-x+50)/150);D.tutam(K.on,x,1096,h*q*r(.6,1.15),S.yel*.7,S.on,x|0,{n:13,rim:S.onUc,kal:4.4,en:.5,az:.14})}}
const yeni=()=>({gok:new Kat(),uzak:new Kat(),orta:new Kat(),zemin:new Kat(),on:new Kat()});
// ---------------------------------------------------------------- 1. Kül Bozkırı: var olan sahne; ufuk bulutu ve mor tekerlek beğenilen v2'deki gibi
function bozkir(hv){const kis0=D.kisiler,b0=Q.bulut;let KS=null;D.kisiler=(t,S)=>{KS=S;return[]};Q.bulut=(t,o)=>o.erit<.5?bulut(t,{...o,kb:o.kb||[.1,.26],ufuk:true}):b0(t,o);const K=Du.yap(hv,'bozkir');D.kisiler=kis0;Q.bulut=b0;
 if(hv=='h1'){const d=K.orta.d,pc=R(KS.pus);for(let y=700;y<GY+20;y++)for(let x=262;x<488;x++){const i=(y*W+x)*4;if(d[i+3])for(let j=0;j<3;j++)d[i+j]=Math.round(d[i+j]+(pc[j]-d[i+j])*.30)}}
 return{L:[K.gok,K.dag,K.uzak,K.orta,K.zemin],on:K.on,S:KS,kisi:[590,892,1172]}}
// ---------------------------------------------------------------- 2. Kemik Ormanı: gece, kemiğe benzeyen ağaçlar, iri ay
// kemik ağaç: gövde boğumlu, dallar kaburga gibi dışa açılıp içe kıvrılır
function kemikAgac(k,{s=1,boy=620,dal=7,ka=30,eg=0,tac=6,yay=1}={}){const H1=new Hacim(1150*k*yay,(boy+330)*k,575*k*yay,(boy+300)*k),r=rng(s),m=M.KIRIK,P=t=>[(eg*boy*t+Math.sin(t*3.1+s)*26)*k,t*boy*k,0],kal=t=>ka*(1-.62*t)*k;const n=Math.round(boy/38);
 for(let i=0;i<n;i++){const a=P(i/n),b=P((i+1)/n),o=[(a[0]+b[0])/2,(a[1]+b[1])/2,0],ra=kal(i/n),rb=kal((i+1)/n);H1.boru(a,o,ra*1.10,ra*.80,m,{s:s+i});H1.boru(o,b,rb*.80,rb*1.12,m,{s:s+i+9})}
 for(let i=0;i<7;i++){const y=i<4?-1:1,L=r(70,150)*k*(i%4<2?1:.7);let p=[y*8*k,r(20,70)*k,8*k];for(let q=1;q<=5;q++){const t=q/5,c=[y*(8*k+L*t),(1-t)**1.6*56*k-6*k*t,(8+26*t)*k];H1.boru(p,c,(17-13*(q-1)/5)*k,(17-13*t)*k,m,{s:s+i});p=c}}
 const kol=(o,yo,g,yk,ka0,kv)=>{let p=o,N1=11;for(let q=1;q<=N1;q++){const t=q/N1,a=t*PI*kv,c=[o[0]+yo*g*Math.sin(a)*(1-.12*t),o[1]+yk*(1-Math.cos(a))*.62-g*.16*t*t,o[2]+Math.sin(a)*g*.22];H1.boru(p,c,ka0*(1-.9*(q-1)/N1)+.8*k,ka0*(1-.9*t)+.8*k,m,{s:s+q});p=c}return p};
 for(let i=0;i<dal;i++)for(const yo of[-1,1]){if(r()<.12)continue;const t=.36+.54*i/dal+r(-.02,.02),o=P(t);kol(o,yo,r(150,215)*k*(1.12-.62*t)*yay,r(120,170)*k*(1.05-.3*t),kal(t)*.60,r(.66,.86))}
 // taç: yukarı uzanıp birbirine kıvrılan kemik parmaklar
 for(let i=0;i<tac;i++){const yo=i%2?1:-1,g=(46+34*(i>>1)+r(-8,8))*k,yk=(250-44*(i>>1)+r(-14,14))*k,o=P(1-.03*(i>>1));let p=o;for(let q=1;q<=9;q++){const t=q/9,c=[o[0]+yo*g*Math.sin(t*2.5)*1.25,o[1]+yk*(t*.62+.38*t*t),Math.sin(t*2)*18*k*yo];H1.boru(p,c,kal(1)*(1-.88*(q-1)/9),kal(1)*(1-.88*t),m,{s:s+i});p=c}}
 return H1}
function orman(){const S=ayar({golge:['#0e0e19','#191d2c','#26343e','#3b5747','#5b7f59'],isik:['#3d5c41','#69925a','#a6c481','#eeeaba'],kenar:'#f6efc6',pus:'#5c8a5e',pusG:.62,bosluk:'#070c09',ortam:'#a9c892',ortamG:.24,kenarG:.85,zerre:['#eee7b8','#b9cf92','#7da468'],gx:1210,gy:300,dagX:1210,dagS:200,yel:.35,
  parca:[[-60,1330,GY],[1500,W+60,GY],[1690,W+60,640]],cuk:[1330,1500],sakin:[470,1290],Lyer:[.42,.72,-.05]});const K=yeni(),g=K.gok;S.ovaIsik=(x,p)=>.34*Math.exp(-Math.abs(x-S.gx)/(260+560*p))-.10*p;S.mz[M.KIRIK]=mlz(['#2a2434','#483f50','#6c6366','#94897a','#b8ab8e'],['#a0956f','#d0c396','#f1e6bf','#fff8e0'],'#fffbe8');
 Q.gok(g,[[0,'#1b2136'],[170,'#22363c'],[360,'#2f5242'],[530,'#4e7a53'],[UF,'#7fa56c']],{ufuk:UF,s:3,gx:S.gx,gy:S.gy,isik:'#d2dc9a',yay:[400,310],guc:.80,n:32,oyna:26});
 // ay
 const ar=196;for(let j=-ar-20;j<=ar+20;j++)for(let i=-ar-20;i<=ar+20;i++){const d=Math.hypot(i,j)+(noise(i/9,j/9,3)-.5)*1.8;if(d<ar){const v=.86-.18*d/ar-(fbm(i/70+4,j/60,6,3)>.56?.17:0)-(fbm(i/26,j/26,9,2)-.5)*.16+(-j-i*.3)/ar*.05;g.koy(S.gx+i,S.gy+j,AY[kis(Math.floor(v*7+(by(i+300,j+300)-.5)*.7),0,6)])}else if(d<ar+18)g.kars(S.gx+i,S.gy+j,R('#eeebb4'),(1-(d-ar)/18)*.55,5)}
 const mb=mal(['#20293a','#26383f','#304b43','#446648','#6a8b57','#a2b777'],'#dcdca0');bulut(g,{x:430,y:236,w:1240,h:190,s:21,m:mb,gx:S.gx,gy:S.gy,n:130,eg:.05});bulut(g,{x:1640,y:470,w:900,h:140,s:41,m:mb,gx:S.gx,gy:S.gy,n:110,eg:-.05});
 // uzak ağaç sıraları: puslu, her sırada biraz daha koyu
 const sira=(t,L,pus,y,ay)=>{for(const[x,k,s,c]of L){const h=kemikAgac(k,{s,boy:430+hash(s,1,3)*180,dal:5,tac:5,ka:26,eg:(hash(s,2,3)-.5)*.12});kondur(t,boya(h,{L:[kis((S.gx-x)/500,-.75,.75),.45,ay],mlz:puslaM(S.mz,S.pus,pus),rim:1,rimEsik:5,gur:.3,ort:.40,dg:.5,golge:60,dolgu:S.dolgu,tx:x|0}),x,y,c)}};
 const r=rng(12),u1=[],u2=[];for(let x=-20;x<W+40;x+=r(74,128))u1.push([x,r(.40,.54),x|0,r()<.5]);for(let x=40;x<W;x+=r(170,280))if(Math.abs(x-S.gx)>150)u2.push([x,r(.66,.84),(x+7)|0,r()<.5]);
 sira(K.uzak,u1,.74,714,.1);sis(K.uzak,{y:700,h:86,c:'#739e68',guc:.75,s:4});sira(K.uzak,u2,.44,742,.05);sis(K.uzak,{y:735,h:62,c:'#5f8f60',guc:.72,s:8});
 D.ova(K.orta,S,{y0:744,y1:GY+2,iz:null,sakin:S.sakin,s:7,kul:.5});sis(K.orta,{y:742,h:40,c:'#5f8f60',guc:.7,s:11});
 // tek büyük işaret: ayın önünde, ötekilerin iki katı ağaç
 {const h=kemikAgac(1.12,{s:4,boy:560,dal:7,ka:40,tac:7,eg:-.03,yay:1.05});const b=boya(h,{L:[.18,.55,-.30],mlz:puslaM(S.mz,S.pus,.06),rim:3,rimEsik:7,gur:.35,yuz:1,ort:.36,dg:.62,golge:120,dolgu:[-.6,.5,.55],tx:9});D.golge(K.orta,b,1216,800,-.1,.12,S.golgeC,.5);kondur(K.orta,b,1216,800);D.yigin(K.orta,1216,804,150,17,S,6)}
 zeminKur(K,S,{ot:.8});{const h=kemikAgac(.98,{s:21,boy:760,dal:6,ka:40,tac:4,eg:.05});const b=boya(h,{L:[.6,.5,-.1],mlz:S.mz,rim:3,rimEsik:7,gur:.35,yuz:1,ort:.26,dg:.55,golge:120,dolgu:S.dolgu});kondur(K.zemin,b,112,GY+6);D.yigin(K.zemin,112,GY+5,120,16,S,2)}
 {const h=kemikAgac(.7,{s:33,boy:640,dal:6,ka:38,tac:4,eg:-.04});kondur(K.zemin,boya(h,{L:[-.6,.5,-.1],mlz:S.mz,rim:2,rimEsik:6,gur:.35,ort:.26,dg:.55,golge:100,dolgu:[.45,.65,.5]}),1830,648)}
 onOt(K,S,[[-30,260,96],[1640,1960,110]]);D.ucusan(K.on,S,6,170);return{L:[K.gok,K.uzak,K.orta,K.zemin],on:K.on,S,kisi:[590]}}
const AY=['#a9ad70','#bcbe80','#cfcf92','#dedca4','#eae6b5','#f3efc6','#faf7d8'].map(R);
// ---------------------------------------------------------------- 3. Kara Irmak: gözyaşından ırmak, üstünde kıldan köprü
function irmak(){const S=ayar({golge:['#090e20','#131c3b','#24345b','#3d5380','#657ca6'],isik:['#525c80','#8f8ca6','#d3bfc2','#f7e5da'],kenar:'#fdeee2',pus:'#b0b6ca',pusG:.8,bosluk:'#060914',ortam:'#b4c0dc',ortamG:.24,kenarG:.85,zerre:['#f2f0f0','#c3cde0','#8f9fbe'],gx:900,gy:430,dagX:900,dagS:200,yel:.3,
  parca:[[-60,1000,GY],[1470,W+60,GY],[1660,W+60,600]],cuk:null,ac:[1000,1470],sakin:[420,980],Lyer:[.30,.74,-.02],tohum:14});const K=yeni(),g=K.gok,YU=788;S.ovaIsik=()=>0;
 Q.gok(g,[[0,'#293c70'],[170,'#3e5792'],[350,'#6480b8'],[520,'#97acd3'],[660,'#b9c9e6'],[YU,'#e2e0ea']],{ufuk:YU,s:9,gx:S.gx,gy:S.gy,isik:'#f8e6da',yay:[380,260],guc:.80,n:34,oyna:30});
 const mb=mal(['#2b395c','#3a4b73','#54678f','#838db0','#bcb6c6','#ecd6d0'],'#fbeade');bulut(g,{x:330,y:250,w:1300,h:260,s:21,m:mb,gx:S.gx,gy:S.gy,n:140,eg:.04});bulut(g,{x:1560,y:236,w:1240,h:230,s:63,m:mb,gx:S.gx,gy:S.gy,n:140,eg:-.05});
 Q.huzme(g,{gx:S.gx,gy:S.gy-150,c:'#f6e4da',guc:.13,s:4,r0:60,r1:560,sik:7});
 // gözyaşı: buluttan dimdik inen ince sağanak
 D.perde(g,{c:'#dfe3ec',x0:560,x1:1290,y0:210,y1:YU+4,guc:.42,eg:0,s:5,sik:2.4});D.perde(g,{c:'#5b6f99',x0:-60,x1:520,y0:180,y1:YU,guc:.44,eg:0,s:9,sik:2});D.perde(g,{c:'#5b6f99',x0:1330,x1:1960,y0:180,y1:YU,guc:.44,eg:0,s:13,sik:2});
 const dm=R('#f6f3f2'),r=rng(31);for(let k=0;k<190;k++){const x=r(W),y=r(260,YU-10),L=r(7,20)*(y/600+.3);for(let j=0;j<L;j++)g.ort(x|0,y+j|0,dm,.25+.6*j/L);if(L>13)g.ort((x|0)+1,y+L-2|0,dm,.7)}
 D.tepe(K.uzak,{f:x=>10+dalga(x,3,300,10,90,5)+58*Math.exp(-(((x-250)/260)**2))+72*Math.exp(-(((x-1650)/280)**2)),m:['#7684a6','#9a9fba','#c3b9c6'],rim:'#f2e8e6',gx:S.gx,pus:'#cdd3e0',pg:.75,s:2,dip:YU+4});
 // köprünün bağlandığı iki kaya: yar takımı uzağa puslanıp yukarı taşınır
 const uc=(P,dy,pus,lx)=>{const S2={...S,mz:puslaM(S.mz,S.pus,pus),parca:P,Lyer:[lx,.62,-.02]},Y=D.yer(S2,S2);const t=new Kat();t.res(Y.b,0,Y.b.oy+Y.y0-dy);for(let y=YU+18;y<H;y++)t.d.fill(0,y*W*4,(y+1)*W*4);K.uzak.ustune(t)};uc([[-60,214,590],[-60,300,700]],196,.30,.55);uc([[1716,W+60,560],[1610,W+60,690]],196,.30,-.55);
 // kıl köprü: üç kalın örgü, iki tutamak, aşağı sarkan saç
 {const k=1,Hk=new Hacim(1700,640,60,250),m=M.KIL,x1=1530,sar=(t,d)=>-d*4*t*(1-t),iz=(t,dy,dz,d)=>[t*x1,dy+(26*t)+sar(t,d)+Math.sin(t*21)*1.2,dz],org=(q,n=5)=>(t,v)=>(Math.sin(t/3.6+v*2.6+q)>0?.24:-.22);
  const ip=(dy,dz,d,rr,q)=>{let p=null;const n=90;for(let i=0;i<=n;i++){const c=iz(i/n,dy,dz,d);if(p)Hk.boru(p,c,rr,rr,m,{doku:org(q+i*1.4),s:q});p=c}};
  ip(0,0,150,10,1);ip(-6,16,156,11,2);ip(3,-16,146,9,3);ip(74,14,118,4.4,4);ip(80,-20,112,3.6,5);
  for(let i=1;i<46;i++){const t=i/46,a=iz(t,0,12,152),b=iz(t+.004*Math.sin(i*3),74,14,118);Hk.boru(a,b,1.8,1.5,m,{s:i})}
  const rr=rng(8);for(let i=0;i<520;i++){const t=rr(.012,.988),o=iz(t,-8,rr(-12,20),154),ob=Math.pow(noise(t*13,2,6),1.8)*2.1,L=(18+190*ob)*rr(.45,1.05),e=rr(-8,14);let p=o;const n=6;for(let q=1;q<=n;q++){const u=q/n,c=[o[0]+e*u*u+Math.sin(u*4+t*40)*3.2*u,o[1]-L*u,o[2]];Hk.boru(p,c,Math.max(.8,2.6*(1-u*.8)),Math.max(.6,2.6*(1-u)),m,{s:i});p=c}}
  const mk={...S.mz,[M.KIL]:mlz(['#0e0a14','#1b1420','#2c222e','#443743','#625460'],['#5a4a58','#94808a','#d8bfba','#fae6da'],'#fff0e4')};kondur(K.uzak,boya(Hk,{L:[-.1,.62,-.35],mlz:mk,rim:2,rimEsik:6,gur:.3,ort:.36,dg:.55,golge:0,ao:.5,dolgu:[.2,.7,.5]}),206,392)}
 // ırmak: göğün koyu aynası; uzakta kara, kıyıya doğru sis tutar
 {const a=new Kat();a.ustune(K.gok);a.ustune(K.uzak);const o=K.orta,kr=['#0d1222','#151c31','#212b45','#35425f'].map(R),is=R('#e9e7ea');
  for(let y=YU;y<H;y++){const d=y-YU,p=kis(d/100);for(let x=0;x<W;x++){const dl=(noise(x/(26+d*.7),y/(2.2+d*.045),4)-.5)*(4+d*.16),sy=kis(Math.round(YU-d*1.55-dl*1.4),150,YU-2),i=(sy*W+kis(Math.round(x+dl*1.6),0,W-1))*4,c=[a.d[i],a.d[i+1],a.d[i+2]],v=noise(x/(44+d*.9),y/(2.6+d*.05),7)*.7+noise(x/11,y/2.2,8)*.3;let q=karis(c,kr[kis(Math.floor(v*4.4-.3),0,3)],.76+.08*p);const pr=Math.exp(-Math.abs(x-S.gx)/(90+260*p));if(v>.70-.16*pr)q=karis(q,is,.18+.5*pr);o.koy(x,y,q)}}
  for(let k=0;k<26;k++){const x=r(80,W-60),y=YU+14+r()**1.4*70,w=8+(y-YU)*.32;for(let a1=0;a1<PI*2;a1+=.03)o.kars(x+Math.cos(a1)*w,y+Math.sin(a1)*w*.17,is,.42,4)}}
 sis(K.orta,{y:YU+1,h:20,c:'#d3d8e4',guc:.72,s:3,ust:1});sis(K.orta,{y:838,h:66,c:'#8b98b6',guc:.40,s:21,ust:1,x0:-200,x1:1100});
 // suya inen kıyı: zeminin önü açık, kara su görünür
 zeminKur(K,S,{ot:.7});onOt(K,S,[[-30,240,86]]);D.ucusan(K.on,S,8,120);return{L:[K.gok,K.uzak,K.orta,K.zemin],on:K.on,S,kisi:[590]}}
// ---------------------------------------------------------------- 4. Ruhlar Yurdu: obanın canlarının tutulduğu yer. İşaret: kafesi kapanmış dev yurt, içi can dolu
const YURT={bal:{golge:['#1f111a','#3f232f','#693f44','#936552','#b98f68'],isik:['#94704a','#c9a466','#ecd089','#fdf1c6'],kenar:'#fff6da',pus:'#e6d09a',ortam:'#ead9ac',gok:['#80604f','#a98658','#cdab69','#e8cc8a','#f8e6b2'],isikGok:'#fff4d2',bl:['#7d5c50','#987259','#b8935f','#d7b674','#efd898','#fcefc6'],blk:'#fffae6',tp:['#bd9470','#d2b07e','#e8cd96'],can:['#fffdf0','#fff0c0','#f3d590'],ic:['#341d2a','#4b2b36','#663f42'],bosluk:'#140f0a',zerre:['#fffbe6','#f6e3b0','#d9bd80'],pg:.7},
 mor:{golge:['#1c1232','#372353','#5d3f78','#8a6399','#b48cb6'],isik:['#8c5f90','#c98bb0','#f1bcc6','#ffe8da'],kenar:'#ffeef0',pus:'#dcaeca',ortam:'#d8b2d0',gok:['#5b3f84','#8b5c9f','#bb82b4','#e5a9c1','#fdd6cb'],isikGok:'#fde2d6',bl:['#60438a','#7d559b','#a26eae','#cc8fbb','#efb8c6','#ffdfd4'],blk:'#fff4ee',tp:['#b689b8','#cba0c2','#e2b9ca'],can:['#fffaf6','#fde3e6','#e6b8d6'],ic:['#1f2150','#302c66','#4a3f7c'],bosluk:'#0d0a1a',zerre:['#fff4f2','#eacbdc','#b896c6'],pg:.7}};
function yurt(tur){const Y=YURT[tur],S=ayar({...Y,pusG:.78,ortamG:.24,kenarG:.85,gx:1180,gy:520,dagX:1180,dagS:210,yel:.3,parca:[[-60,W+60,GY],[-60,190,664],[1700,W+60,744]],cuk:null,sakin:[430,1330],Lyer:[.4,.72,-.04],tohum:21});const K=yeni(),g=K.gok,yx=1180;S.ovaIsik=(x,p)=>.42*Math.exp(-Math.abs(x-yx)/(240+520*p))*(1-p*.4)-.06;
 Q.gok(g,Y.gok.map((c,i)=>[[0,190,370,540,UF][i],c]),{ufuk:UF,s:5,gx:yx,gy:560,isik:Y.isikGok,yay:[520,330],guc:.72,n:34,oyna:24});const mb=mal(Y.bl,Y.blk);
 bulut(g,{x:400,y:250,w:1420,h:210,s:91,m:mb,gx:yx,gy:560,n:150,eg:.04});bulut(g,{x:1640,y:300,w:1000,h:190,s:41,m:mb,gx:yx,gy:560,n:130,eg:-.05});bulut(g,{x:300,y:UF-4,w:1000,h:130,s:27,m:mb,gx:yx,gy:560,n:110,erit:.42,ufuk:true});
 D.tepe(K.uzak,{f:x=>12+dalga(x,3,380,12,110,5)+40*Math.exp(-(((x-420)/380)**2))+46*Math.exp(-(((x-1700)/300)**2)),m:Y.tp,rim:Y.kenar,gx:yx,pus:S.pus,pg:Y.pg,s:2,dip:UF+8});
 D.ova(K.uzak,S,{y0:UF+6,y1:746,iz:null,sakin:S.sakin,s:9,kul:.5});
 // sıra sıra küçük yurt: hepsinin duman deliğinden solgun can ışığı sızar
 const can=Y.can.map(R),kucuk=(t,x,y,k,pus,s)=>{const Hn=yurtKur(k,{s,kapali:1});halo(t,x,y-150*k|0,130*k|0,Y.can[1],.5);const b=boya(Hn,{L:[kis((yx-x)/420,-.7,.7),.5,-.1],mlz:puslaM(S.mz,S.pus,pus),rim:1,rimEsik:6,gur:.3,ort:.4,dg:.5,golge:60,dolgu:S.dolgu,tx:x|0});kondur(t,b,x,y);for(let i=0;i<5*k*8;i++){const q=rng(s*9+i);t.koy(x+q(-15,15)*k,y-q(196,300)*k,can[i%2])}for(let j=0;j<46*k;j++)for(let i=-12*k;i<12*k;i++)t.koy(x+i,y-8*k-j,can[Math.abs(i)<8*k&&j<40*k?1:2])};
 for(const[x,y,k,p,s]of[[150,706,.20,.62,3],[300,712,.24,.58,4],[452,705,.19,.64,5],[596,714,.23,.58,6],[742,708,.20,.62,7],[1590,708,.21,.62,8],[1742,714,.25,.56,9],[1890,707,.20,.62,10]])kucuk(K.uzak,x,y,k,p,s);
 D.ova(K.orta,S,{y0:746,y1:GY+2,iz:null,sakin:S.sakin,s:9,kul:.5});for(const[x,y,k,p,s]of[[352,770,.42,.36,13],[1672,776,.44,.34,15]])kucuk(K.orta,x,y,k,p,s);
 // dev yurt
 {const t=K.orta,k=1.5,by0=788,Hn=yurtKur(k,{s:3});halo(t,yx,by0-280,470,Y.can[1],.34,8);{const A1=yurtKur(k,{s:3,arka:1}),m1=mlz([...Y.ic.slice(0,1),...Y.ic],[Y.ic[1],Y.ic[2]],Y.ic[2]);kondur(t,boya(A1,{L:[0,.5,.3],mlz:{[M.KECE]:m1},rim:0,cizgi:0,gur:.4,ort:.45,dg:.3,golge:0,ao:0,isik:.4}),yx,by0)}const r=rng(17);
  const canlar=(n,on)=>{for(let i=0;i<n;i++){const a=r(PI*2),q=Math.sqrt(r()),x=yx+Math.cos(a)*q*(on?280:300),y=by0-190-Math.sin(a)*q*(on?165:180)-(1-Math.abs(x-yx)/320)*60,b=r()<.16?5:r()<.5?3.4:2.2;halo(t,x|0,y|0,b*5.5|0,Y.can[1],.62,5);for(let j=-b*1.35;j<=b;j++)for(let i1=-b;i1<=b;i1++)if(Math.hypot(i1,j<0?j/1.35:j)<=b*(j<0?1+j/b/2.6:1))t.koy(x+i1,y+j,can[Math.hypot(i1,j)<b*.55?0:1]);for(let j=0;j<b*3.2;j++)t.orts(x+Math.sin(j*.5+i)*1.4|0,y-b*1.35-j|0,can[1],.6*(1-j/b/3.2),4)}};
  canlar(120,0);const b=boya(Hn,{L:[.0,.5,-.42],mlz:puslaM(S.mz,S.pus,.05),rim:2,rimEsik:7,gur:.35,ort:.30,dg:.5,golge:0,ao:.8,dolgu:[-.45,.6,.5],tx:3});kondur(t,b,yx,by0);canlar(26,1);D.yigin(t,yx,by0+3,430,13,S,6)}
 zeminKur(K,S,{ot:.7});onOt(K,S,[[-30,280,96],[1640,1960,100]]);D.ucusan(K.on,S,4,170);return{L:[K.gok,K.uzak,K.orta,K.zemin],on:K.on,S,kisi:[590]}}
// yurt: kafes duvar, tepede halka, üstünde keçe; kapali: küçük, bütünüyle keçe örtülü
function yurtKur(k,{s=3,kapali=0,arka=0}={}){const Rr=230*k,hw=150*k,hc=170*k,cr=44*k,Hn=new Hacim(Rr*2.5,(hw+hc)*1.32,Rr*1.25,(hw+hc)*1.26,.07),r=rng(s);
 const duv=(t,v,e=0)=>[Math.sin(t)*(Rr+e)*(1+.05*Math.sin(v*PI)),v*hw,Math.cos(t)*(Rr+e)*.8],cat=(t,v,e=0)=>{const a=duv(t,1,e),q=Math.sin(v*PI)*20*k;return[a[0]*(1-v)+Math.sin(t)*cr*v,hw+hc*v+q+e*.5,a[2]*(1-v)+Math.cos(t)*cr*v]};
 if(arka){const b=1.5;Hn.yuzey((u,v)=>duv(u,v,-6*k),40,5,M.KECE,{u0:PI/2-.05,u1:PI*1.5+.05,al:(u,v)=>(fbm(u*3,v*3,s,2)-.5)*.5});Hn.yuzey((u,v)=>cat(u,v,-6*k),40,8,M.KECE,{u0:PI/2-.05,u1:PI*1.5+.05,al:(u,v)=>(fbm(u*3,v*3,s+2,2)-.5)*.5});Hn.levha([0,4*k,0],[Rr*.98,0,0],[0,0,Rr*.78],M.KECE,{sil:(u,v)=>Math.hypot(u,v)>1});return Hn}
 const nd=Math.max(14,Math.round(30*Math.min(1,k+.3)));
 if(!kapali){for(let i=0;i<nd;i++)for(const yo of[-1,1]){const t0=i/nd*PI*2-PI;if(Math.cos(t0)<-.1)continue;let p=null;for(let q=0;q<=6;q++){const v=q/6,c=duv(t0+yo*v*.62,v,yo*1.4*k);if(p)Hn.boru(p,c,2.9*k,2.9*k,M.AHSAP,{s:i});p=c}}
  for(let i=0;i<26;i++){const t=i/26*PI*2-PI;if(Math.cos(t)<-.2)continue;let p=null;for(let q=0;q<=6;q++){const c=cat(t,q/6,0);if(p)Hn.boru(p,c,3.6*k,3*k,M.AHSAP,{s:i});p=c}}
  // kafesi kapatan demir kuşaklar
  for(const v of[.05,.5,1])for(let i=0,p=null;i<=64;i++){const c=duv(i/64*PI-PI/2,v,5*k);if(p)Hn.boru(p,c,(v==1?6:4.6)*k,(v==1?6:4.6)*k,M.DEMIR,{s:2});p=c}for(let i=0,p=null;i<=40;i++){const c=cat(i/40*PI-PI/2,.52,4*k);if(p)Hn.boru(p,c,4*k,4*k,M.DEMIR,{s:2});p=c}
  // yanlarda kalan keçe
  for(const y of[-1,1])Hn.yuzey((u,v)=>{const t=y*(.98+u*.62+.12*Math.sin(v*7+y));return v<.5?duv(t,v*2,8*k):cat(t,(v-.5)*2*.96,8*k)},30,24,M.KECE,{sil:(u,v)=>u<.18+.5*fbm(v*5,u*2+y,s,3)-.12,al:(u,v)=>Math.sin(u*26+v*3)*.16+(fbm(u*4,v*6,s+3,2)-.5)*.5})}
 else{Hn.yuzey((u,v)=>duv(u,v,6*k),60,6,M.KECE,{u0:-PI/2,u1:PI/2,al:(u,v)=>Math.sin(u*22)*.14+(fbm(u*3,v*4,s,2)-.5)*.4-(v<.1?.2:0)});Hn.yuzey((u,v)=>cat(u,v,6*k),60,8,M.KECE,{u0:-PI/2,u1:PI/2,v1:.97,al:(u,v)=>Math.sin(u*16)*.12+(fbm(u*3,v*5,s+4,2)-.5)*.4})}
 for(let i=0,p=null;i<=30;i++){const a=i/30*PI*2,c=[Math.cos(a)*cr*1.06,hw+hc+Math.sin(a)*5*k,Math.sin(a)*cr*.7];if(p)Hn.boru(p,c,6.5*k,6.5*k,kapali?M.AHSAP:M.DEMIR,{s:4});p=c}
 return Hn}
// ---------------------------------------------------------------- 5. Demir Saray: demir dağın kapısı, kara demir saray, ışıksız yanan ocak
function saray(){const S=ayar({golge:['#0a0c17','#161a2b','#293048','#494c66','#746878'],isik:['#6b3b4a','#ab4b53','#e57b6d','#ffc4a6'],kenar:'#ffd2b8',pus:'#d8675f',pusG:.72,bosluk:'#08060c',ortam:'#d59a94',ortamG:.22,kenarG:.85,zerre:['#ffd2bd','#ee8a7c','#b54a50'],gx:1060,gy:520,dagX:1060,dagS:250,yel:.15,
  ovaOt:['#5a3244','#83404c','#a95254','#cb695f','#e6866f','#fbb092'],ovaKul:['#54445c','#6f5468','#8f6872','#b0807d','#cf9f90'],parca:[[-60,W+60,GY],[-60,230,640],[1640,W+60,700]],cuk:null,sakin:[430,1330],Lyer:[.35,.72,-.05],tohum:31});const K=yeni(),g=K.gok,X=S.gx;S.ovaIsik=(x,p)=>.44*Math.exp(-Math.abs(x-X)/(200+620*p))*(1-p*.45)+.02;
 Q.gok(g,[[0,'#4e1c36'],[170,'#7a273e'],[340,'#a93746'],[500,'#d24f50'],[UF,'#f08872']],{ufuk:UF,s:3,gx:X,gy:500,isik:'#ffb69c',yay:[330,300],guc:.95,n:32,oyna:26});const mb=mal(['#3c1a2f','#5a2238','#832c40','#b0404a','#d86660','#f39a86'],'#ffc4ac');
 bulut(g,{x:260,y:230,w:1200,h:230,s:21,m:mb,gx:X,gy:420,n:140,eg:.05});bulut(g,{x:1720,y:250,w:1100,h:220,s:63,m:mb,gx:X,gy:420,n:140,eg:-.05});
 // dağ yarılır: aynı dağın iki boynuzu, arası kapı
 {const s=940,m=dag(s),mz={[M.DEMIR]:mlz(['#131626','#1c2134','#2b3248','#41475f','#5f5e74'],['#6e4452','#a85057','#de7469','#ffba9e'],'#ffccb0'),[M.SUS]:mlz(['#6b2a38','#a03c44','#d2605a'],['#ec7f70','#ffa98e','#ffdcc4'],'#ffe6d2'),[M.IS]:mlz(['#161a2a','#23293e','#383e56','#55546c'],['#7e3f48','#bd5a58','#f0907e','#ffcdb6'],'#ffd4be')};
  const b=boya(m,{L:[.0,.5,-.5],mlz:mz,rim:2,rimEsik:s*.03,gur:.3,yuz:1,golge:140,ort:.33,dg:.66,dolgu:[-.5,.5,.4],lamba:[{x:0,y:.30*s,z:.12*s,r:.26*s,g:1.35},{x:0,y:.66*s,z:.1*s,r:.2*s,g:1.1}],aoR:[3,s*.03,s*.07]});const t=K.uzak,ac=205;
  for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++){const q=(j*b.w+i)*4;if(!b.d[q+3])continue;const sx=i-b.ox,yk=(b.oy-j)/s,orta=(sx<0?-1:1);if(m.m[j*b.w+i]==M.IS&&Math.abs(sx)<.062*s&&yk>.12)continue;const Y=UF+50-b.oy+j;if(Y<UF+58)t.koy(X+sx+orta*ac,Y,[b.d[q],b.d[q+1],b.d[q+2]])}
  const ps=R(S.pus);for(let y=UF-330;y<UF+60;y++)for(let x=0;x<W;x++)t.kars(x,y,ps,.05+.62*kis((y-UF+300)/350)**1.6*(Math.abs(x-X)<ac?0:1),8)}
 // saray: kara demirden, basamak basamak; ışığı önüne almaz, arkadan yer
 {const Hn=new Hacim(620,600,310,566,.05),m=M.DEMIR,r=rng(6),per=(q=0)=>(u,v,x,y)=>{const a=Math.abs(((u*3+3)%1)-.5),b=Math.abs(((v*4+4)%1)-.5);return(a>.46||b>.46?-.4:0)+(a>.40&&a<.44&&b>.36&&b<.42?.4:0)+(noise(x/14,y/9,3)-.5)*.35};
  // demir otağ: silindir duvar, içe kavisli çatı, tepede duman halkası ve boynuz
  const otag=(x,y,Rr,hd,hc,z=0,n=14)=>{const pl=(u,v,kv)=>{const a=Math.abs((((u/PI*n)%1)+1)%1-.5),b=Math.abs(((v*kv)%1)-.5);return(a>.455||b>.455?-.42:0)+(a>.37&&a<.43&&b>.34&&b<.42?.42:0)+(noise(u*9,v*7,n)-.5)*.32};
   Hn.yuzey((u,v)=>[x+Math.sin(u)*Rr*(1-.06*v),y+v*hd,z+Math.cos(u)*Rr*.7],44,6,m,{u0:-PI/2,u1:PI/2,al:(u,v)=>pl(u,v,Math.max(1,Math.round(hd/44)))});
   const cat=(u,v,e=0)=>{const q=(1-v)**1.55*.94+.10,rr=(Rr+12*(1-v)**6+e)*q;return[x+Math.sin(u)*rr,y+hd-7*(1-v)**8+v*hc,z+Math.cos(u)*rr*.7]};Hn.yuzey(cat,44,14,m,{u0:-PI/2,u1:PI/2,al:(u,v)=>pl(u,v,Math.max(2,Math.round(hc/40)))+.05});
   for(let i=0,p=null;i<=26;i++){const c=cat(i/26*PI-PI/2,0,3);if(p)Hn.boru(p,c,Rr*.035+2,Rr*.035+2,m,{s:2});p=c}for(let i=0,p=null;i<=20;i++){const a=i/20*PI*2,c=[x+Math.cos(a)*Rr*.13,y+hd+hc+Math.sin(a)*3,z+Math.sin(a)*Rr*.09];if(p)Hn.boru(p,c,Rr*.03+2,Rr*.03+2,m);p=c}};
  const boy=(x,y,h,rr,e,z=20)=>{let p=[x,y,z];for(let q=1;q<=11;q++){const t=q/11,c=[x+e*Math.sin(t*2.7)*h*.36,y+h*t,z];Hn.boru(p,c,rr*(1-.93*(q-1)/11),rr*(1-.93*t),m,{s:q});p=c}};
  // eğimli demir taban, iki kademe
  const tab=(w,y,h,d1,eg,z)=>{const al=per();Hn.yuzey((u,v)=>[(u-.5)*(w-2*eg*v),y+v*h,z+d1/2-eg*v*.8],1,1,m,{duz:true,al:(u,v,x,yy)=>al(u*w/150,v*h/150,x,yy)});Hn.levha([0,y+h,z],[(w-2*eg)/2,0,0],[0,0,d1/2-eg*.8],m,{al:()=>.1});for(let i=0,p=null;i<=1;i++){const c=[(i-.5)*(w-2*eg+10),y+h,z+d1/2-eg*.8];if(p)Hn.boru(p,c,6,6,m);p=c}};
  tab(560,0,92,240,20,0);tab(430,92,52,190,12,-6);otag(0,144,168,104,206,-10,16);for(const yo of[-1,1]){otag(yo*214,92,58,96,104,30,9);boy(yo*262,64,214,17,yo,44);boy(yo*150,150,150,11,yo,40)}boy(-9,470,86,8,-1.2,-10);boy(9,470,86,8,1.2,-10);
  const b=boya(Hn,{L:[.0,.55,-.45],mlz:{...S.mz,[m]:mlz(['#0a0c16','#131726','#1f2539','#323950','#4b506a'],['#5f3f50','#984d58','#d66c66','#ffb497'],'#ffcbae')},rim:2,rimEsik:8,gur:.35,yuz:1,ort:.36,dg:.66,golge:110,dolgu:[-.5,.55,.5],aoR:[3,8,18,30]});const t=K.uzak;halo(t,X,UF-250,330,'#ffb69c',.55,8);kondur(t,b,X,UF+44);
  // kapı: içi karanlık değil, sönük kor rengi
  const kw=62,kh=132;for(let j=0;j<kh+kw;j++)for(let i=-kw;i<=kw;i++){const u=j>kh?Math.hypot(i,(j-kh)*.9):Math.abs(i);if(u>kw)continue;const e=kw-u;t.koy(X+i,UF+42-j,e<4?R('#ffb497'):e<11?R('#171b2b'):karis('#7c2436','#e8686a',kis(j/(kh+kw)*.75+(by(i+99,j)-.5)*.22)))}}
 D.ova(K.uzak,S,{y0:UF+36,y1:752,iz:null,sakin:S.sakin,s:4,kul:.5});D.ova(K.orta,S,{y0:752,y1:GY+2,iz:null,sakin:S.sakin,s:4,kul:.5});
 // Erlik'in ocağı: alevi kara, çevresine ışık vermez; yalnız kenarı seçilir
 {const t=K.orta,x0=X,y0=806,Hn=new Hacim(300,130,150,104,.2);let p=null;for(let i=0;i<=30;i++){const a=i/30*PI*2,c=[Math.cos(a)*92,34,Math.sin(a)*56];if(p)Hn.boru(p,c,13,13,M.DEMIR,{s:3});p=c}Hn.yuzey((u,v)=>[Math.sin(u)*(92-v*34),34-v*34,Math.cos(u)*(56-v*20)],40,6,M.DEMIR,{u0:-PI/2,u1:PI/2,al:(u,v)=>(noise(u*6,v*4,3)-.5)*.5});for(const a of[-1,1])Hn.boru([a*62,20,30],[a*92,-6,44],10,7,M.DEMIR,{s:5});
  const al=(yy,n,g,h)=>{const DL=[[0,1,.62],[-.42,.74,.42],[.40,.82,.44],[-.80,.48,.30],[.78,.54,.30],[.14,.62,.40],[-.20,.9,.34]];for(let j=0;j<h;j++)for(let i=-g*1.6|0;i<=g*1.6;i++){const v=j/h;let en=-1;
   // diller: dipte birleşir, uca doğru kıvrılıp incelir
   for(let q=0;q<DL.length;q++){const[ox,hq,gq]=DL[q],w=v/hq;if(w>1)continue;const kay=ox*g*(1-.30*w)+Math.sin(w*6.4+q*2.3+n)*g*.15*w**.7+w*w*g*(q%2?-.10:.16),gn=g*gq*Math.min(1,(1-w)*1.9)**.9*(.55+.45*Math.sin(Math.min(1,w*1.5+.25)*PI*.62))+.8;en=Math.max(en,(1-Math.abs(i-kay)/gn)*gn)}
   if(en<=0)continue;const f=noise(i/8,j/30,n+9);t.koy(x0+i,yy-j,en<2.6?R('#ff9a86'):en<5.5?R('#a8324a'):en<9?R('#4a1c34'):R(f>.68?'#241830':f>.42?'#150f1e':'#0b0812'))}};
  D.golge(t,boya(Hn,{L:[-.3,.5,-.3],mlz:S.mz}),x0,y0,.1,.2,S.golgeC,.5);al(y0-34,1,70,268);const b=boya(Hn,{L:[-.45,.55,-.3],mlz:S.mz,rim:2,rimEsik:7,gur:.35,ort:.36,dg:.55,golge:60,dolgu:[-.5,.55,.5]});for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++)if(j<b.oy-52)b.d[(j*b.w+i)*4+3]=0;kondur(t,b,x0,y0);D.yigin(t,x0,y0+4,110,9,S,4)}
 zeminKur(K,S,{ot:0,tas:120});D.ucusan(K.on,S,4,150);return{L:[K.gok,K.uzak,K.orta,K.zemin],on:K.on,S,kisi:[590]}}
const KARE={h1:()=>bozkir('h1'),h2:()=>bozkir('h2'),orman,irmak,yurt_bal:()=>yurt('bal'),yurt_mor:()=>yurt('mor'),saray};
if(require.main===module){const[kl,...L]=process.argv.slice(2);fs.mkdirSync(kl,{recursive:true});for(const ad of L.length?L:Object.keys(KARE)){const z=Date.now(),{L:ka,on,S,kisi}=KARE[ad](),t=new Kat();for(const k of ka)t.ustune(k);const{t:kt,ms}=kisiler(S,kisi),arka=new Kat();arka.d.set(t.d);arka.ustune(on);Q.pngYaz(path.join(kl,ad+'_arka.png'),W,H,arka.d);t.ustune(kt);t.ustune(on);Q.pngYaz(path.join(kl,ad+'.png'),W,H,t.d);Q.pngYaz(path.join(kl,ad+'_maske.png'),W,H,ms.d);console.log(ad,Date.now()-z,'ms')}}
