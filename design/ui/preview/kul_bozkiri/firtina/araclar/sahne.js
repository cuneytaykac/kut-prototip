// Ortak sahne: üç ekranlık düz odanın başı, oyundaki boyda (1920x1080). node sahne.js <a|b|c> <kareler 0-79|12> <klasör>
// Akış: 0,35 boş ova; 0,35-0,90 kenardan yüklenir; 2,10'a dek durur; 3,30'a dek sağa ilerler; 4,00'e dek savrulup dağılır
const D=require('../../oyun_katman/araclar/oda.js'),{O,W,H,FX,GR,N,KLP,nt}=require('./govde.js'),{kis,sm,R,noise}=O,dip=require('./dip.js'),fs=require('fs'),path=require('path');
const FPS=20,DUR=620,HIZ=360,Z={gel:.35,dur:.90,git:2.10,bit:3.30,son:4.0};
const onu=t=>{if(t<Z.gel)return-420;if(t<Z.dur){const q=(t-Z.gel)/(Z.dur-Z.gel),e=1+2.1*Math.pow(q-1,3)+1.1*Math.pow(q-1,2);return-420+(DUR+420)*e}if(t<Z.git)return DUR;return DUR+HIZ*(Math.min(t,Z.bit+.25)-Z.git)};
const guc=t=>t<Z.gel?0:t<Z.dur?kis((t-Z.gel)/.25):t<Z.bit?1:1-kis((t-Z.bit)/.6);
D.ucEkran();D.diz([['balbal_1',330],['ot_3',210],['ot_2',520],['ot_1',690],['ot_4',930],['ot_5',1180],['ot_3',1420],['kagni_tekeri',1560],['ot_2',1700]]);
const KM=D.kareler[0].kormos,kr=new Map(),ac=f=>{if(!kr.has(f))kr.set(f,O.pngOku(f));return kr.get(f)},KA=path.join(O.A,'kare/');
const yuru=(F,x,y,yol)=>{const k=Math.floor(yol/KM.adim*KM.n)%KM.n,X=Math.round(x-(KM.w-1-KM.ox)),Y=Math.round(y+2-KM.oy);D.bas(F,ac(KA+'kormos_walk.png'),k*KM.w,0,KM.w,KM.h,X,Y,1,1);D.bas(F,ac(KA+'kormos_walk_eye_glow.png'),k*KM.w,0,KM.w,KM.h,X,Y,1,1)};
// gövdeyi sahneye basar. sav: dağılma 0..1; satırlar geriye ve yukarı kaçar, kül kenardan aşınır
function govde(F,s,on,gy,sav=0){const X0=Math.round(on)-FX,Y0=gy-GR;for(let y=0;y<H;y++){const Y=Y0+y;if(Y<0||Y>=F.h)continue;for(let x=0;x<F.w;x++){let sx=x-X0,sy=y;if(sav>0){const n=nt(x*.28+y*.05,y*.9),k=sav*sav;sx+=Math.round(k*(260+620*n));sy+=Math.round(k*(40+120*nt(x*.2,y*.3+90)))}if(sx<0)sx=((sx%300)+300)%300;if(sx>=W||sy<0||sy>=H)continue;const c=s[sy*W+sx];if(!c)continue;if(sav>0){const e=nt(sx*.33+40,sy*1.25)*.72+kis((sx-FX+900)/1200)*.28;if(e>1.06-sav*1.12)continue}const p=KLP[c-1],i=(Y*F.w+x)*4;F.d[i]=p[0];F.d[i+1]=p[1];F.d[i+2]=p[2]}}}
function gosterge(F){const k=(x,y,w,h,c)=>{c=c.map(v=>Math.round(v*255));for(let j=y*4;j<(y+h)*4;j++)for(let i=x*4;i<(x+w)*4;i++)dip.px(F,i,j,c)};for(let i=0;i<5;i++)k(8+i*10,8,7,7,i<4?[.86,.55,.24]:[.25,.22,.25]);k(9,21,5,5,[1,.8,.3]);k(8,34,42,4,[.12,.1,.14]);k(25,34,1,4,[.3,.28,.32]);k(37,34,1,4,[.3,.28,.32])}
let S=null;
function kare(f,{kisi=1,hud=1,sav=null,on=null,t0=null}={}){const t=t0??f/FPS,o=on??onu(t),g=guc(t),gy=960,dg=sav??kis((t-Z.bit)/(Z.son-Z.bit));
 D.kur((F,_,X0)=>{if(g>0&&dg<1)govde(F,S.ciz(Math.floor(t*(S.kare||10)+1e-6)/(S.kare||10)),o,gy,dg);if(g>0){dip.akinti(F,o,gy,t,g);dip.savrulan(F,o,gy,t,g)}
  if(kisi){const ks=Z.git+.12,kt=1.0,kx=770+(t<ks?0:Math.min(t-ks,kt)*520),kos=t>=ks&&t<ks+kt,yx=505+(t<Z.git?0:Math.min(t,Z.bit+.3)-Z.git)*240;if(t<Z.git||t>Z.bit+.3)D.kormos(F,t*1000+300,yx,gy,1);else yuru(F,yx,gy,yx-505);D.cirak(F,kos?'run':'idle',kos?(t-ks)*1000:t*1000,kx,gy)}},
  x=>{const d=x-o;return g*(d<-300?1.2:d<60?1.5:1.5*kis(1-(d-60)/620))*(.8+.35*Math.sin(t*13-x/47))});
 const F=D.ciz(Math.round(t*30),1920,{cam:0,sade:0});if(hud)gosterge(F);return F}
module.exports={kare,sec:m=>{S=m},onu,FPS,Z,govde,gosterge,D};
if(require.main===module){const[m,ks,kl]=process.argv.slice(2);S=require('./'+m+'.js');fs.mkdirSync(kl,{recursive:true});for(const q of ks.split(',')){const[a,b]=q.split('-').map(Number);for(let f=a;f<=(b??a);f++){const F=kare(f);O.pngYaz(path.join(kl,'k_'+String(f).padStart(4,'0')+'.png'),F.w,F.h,F.d)}}}
