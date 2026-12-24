// node zemin.js : 64 piksellik zemin takımı. Onaylı yarın kaya ve kül dili (doga.js/yer) her yöne dikişsiz dönen dokuya çevrildi.
// İki ışıkta yazılır: acik (gün gören yar) ve koyu (toprağın altı); yerleşim ikisinde birebir aynıdır.
const O=require('./ortak.js'),{noise,rng,kis,sm,karis,R,by,mlz,boya,Hacim,MZ:M,Tuval,pnoise,karo,mod,defter,hash}=O,DE=require('./dere.js');const S=O.ayar().S,H4=64,PX=2048,PY=256,{N,F}=karo(PX,PY);
// süs olan iç kenarlar basılan üst kenardan sönük kalsın: parlak çizgi yalnız kül örtüsünde tam
const sus=(m,t)=>({...m,k:karis(m.k,m.i[1],t)});const MZL={...S.mz,[M.TAS]:sus(S.mz[M.TAS],.50),[M.TOPRAK]:sus(S.mz[M.TOPRAK],.70)};
const LY=[.42,.72,.12],KOYU=(x,y,l,a)=>[l*.07-.05,(a-.38)*.55+.195];
const ortakB=(koyu,ek={})=>({L:LY,mlz:MZL,rim:2,rimEsik:13,rimAz:.47,rimUst:koyu?1e9:null,sar:1,yuz:0,gur:.35,ek:koyu?KOYU:null,dg:.62,ort:.42,dolgu:S.dolgu,golge:60,isik:.80,esik:.34,aoR:[3,8,18,34],...ek});
// ---- kaya tabakaları: yumuşak, sert, yumuşak, sert; 256 pikselde bir başa döner
const SR=[0,66,112,198,256],mk=k=>mod(k,4),sert=k=>k%2===1;
const sinir=(k,x)=>{const m=mk(k);return 256*Math.floor(k/4)+SR[m]+(pnoise(x*6/PX,.5,30,6)-.5)*34+(pnoise(x*14/PX,m*3.1,31,14)-.5)*26+(pnoise(x*54/PX,m*1.7,32,54)-.5)*10+(pnoise(x*228/PX,m,33,228)-.5)*4};
function tabaka(x,y){const y0=mod(y,256);let k=-2;while(sinir(k+1,x)<=y0)k++;const u=sinir(k,x),v=sinir(k+1,x);return[mk(k),y0-u,v-y0,v-u]}
const yuz=(k,c,n)=>{const id=k*4001+mod(c,n)*13,h=q=>hash(k*31+mod(c,n),q,31+id%7);return{g:(h(1)-.5)*.9,e:(h(2)-.6)*.8,k:h(3)*9,a:(h(4)-.5)*.36,j:h(5)<.5}};
function kaya(x,y){const[k,ust,alt,h]=tabaka(x,y);
 // sert tabaka yer yer ufalanır: kesintisiz tuğla sırası gibi durmasın
 const ufal=(N(x,k*97,150,256,60)*.92+N(x,y,40,60,61)*.08);if(sert(k)&&ufal<.61){const n=k==1?12:10,w=PX/n,X=x+(pnoise(y*37/PY,k,35,999,37)-.5)*12+ust*.12;let c=Math.floor(X/w);const L=q=>(q+(hash(mod(q,n),k,34)-.5)*.7)*w;if(X<L(c))c--;else if(X>=L(c+1))c++;const xl=L(c),xr=L(c+1),a=yuz(k,c,n),b=yuz(k,c+7001,n),m=(xl+xr)/2;let z=Math.min(a.k+a.g*(X-m)*.22+a.e*(ust-h/2)*.7,b.k+5-b.g*(X-m)*.30+b.e*(ust-h/2)*.9);const e=Math.min(ust*1.2,alt,a.j?X-xl:99,yuz(k,c+1,n).j?xr-X:99);z=kis(z,-6,16)+17-(e<6?(6-e)**2*.22:0);return[z,e,a.a+.10,1]}
 let z=(F(x,y,62,30,37,2)-.5)*24+(N(x,y,17,11,38)-.5)*5,a=(F(x,y,60,22,39,2)-.5)*.5,t=0;const ng=36,nv=6,G=PX/ng,V=PY/nv,ci=Math.floor(x/G),cj=Math.floor(y/V);
 for(let i=-1;i<2;i++)for(let j=-1;j<2;j++){const id=mod(ci+i,ng)*911+mod(cj+j,nv);if(hash(id,1,31)>.15)continue;const ox=(ci+i+.2+.6*hash(id,2,31))*G,oy=(cj+j+.2+.6*hash(id,3,31))*V,r=6+hash(id,4,31)*13,an=Math.atan2(y-oy,(x-ox)/1.35),rr=r*(.82+.3*noise(an*1.6+5,id,31)),dd=Math.hypot((x-ox)/1.35,y-oy)/rr;if(dd<1){const fz=Math.min(1-(x-ox)/r*.35,1.05+(x-ox)/r*.3-(y-oy)/r*.4,1.25+(y-oy)/r*.5)*r*.62-dd*dd*r*.35;if(fz+4>z*.4){z=8+fz;t=1;a=(hash(id,5,31)-.5)*.3+.1}}else if(dd<1.18)a-=.22}
 z-=Math.max(0,8-ust)*.9;return[z,99,a-(ust<7?.22:0),t]}
const nokta=(x,y,q)=>[14+q[0]+(noise(x/5,y/4,3)-.5)*1.6,q[3]?M.TAS:M.TOPRAK,q[2]];
// kutuyu kenar payıyla çizer, sonra keser: f(x,y) yukarıdan aşağı pikselle
function levha(x0,y0,w,h,f,koyu,ek,pay=40){const W=w+2*pay,HH=h+2*pay,Hn=new Hacim(W,HH,0,HH-1,0);Hn.kabart((px,py)=>f(px-pay+x0,HH-1-py-pay+y0),0,0,W,HH);const b=boya(Hn,{...ortakB(koyu,ek),tx:x0-pay,ty:y0-pay}),t=new Tuval(w,h);for(let y=0;y<h;y++)for(let x=0;x<w;x++){const s=((y+pay)*W+x+pay)*4,q=(y*w+x)*4;for(let k=0;k<4;k++)t.d[q+k]=b.d[s+k]}return t}
// ---- kül örtüsü: basılan üst yüzey. d: hücre tepesinden aşağı uzaklık
const tepeY=x=>1.4+(N(x,40,34,256,40)-.5)*3+(N(x,9,9,256,41)-.5)*1.4,kal=x=>13+11*N(x,1,38,256,17)+N(x,3,7,256,19)*5;
const ortu=(x,d,bitis=0)=>{const y0=tepeY(x)+bitis,c=kal(x);d-=y0;if(d<0||d>c+(N(x,d,6,5,18)-.5)*6)return null;const st=F(x,d,70,26,33,3),km=N(x,d,5.5,4,72);return[30+9*(1-Math.exp(-d/4))-Math.max(0,d-c+5)*1.6+(N(x,d,12,6,8)-.5)*5,d>4.5&&(st>.60||km>.86)?M.IS:M.KUL,(N(x,d,26,7,9)-.5)*.6+(d<4?.42:-.05)-d/c*.25]};
// ---- kenar çıkıntısı: sert tabaka dışarı taşar, yumuşak tabaka içeri kaçar (artı: içeri)
const yanCik=(y,x,i)=>{const[k,u,v]=tabaka(x,y),yu=q=>sert(q)?-7+hash(mk(q),i,7)*4:4+hash(mk(q),i,7)*5,t=kis((7-v)/7)*.9;return kis(yu(k)*(1-t)+yu(k+1)*t+(pnoise(y*15/PY,i,4,999,15)-.5)*7+(pnoise(y*43/PY,i,3,999,43)-.5)*4,-9,11)};
const DIS=12,IC=44;// kenar parçası hücre sınırının 12 piksel dışından 44 piksel içine kadar uzanır
// iç sınırı tırtıklı eritir
const erit=(t,u)=>{for(let y=0;y<t.h;y++)for(let x=0;x<t.w;x++){const v=u(x,y);if(v<by(x,y))t.d[(y*t.w+x)*4+3]=0}return t};
function takim(koyu){const P={};
 P.dolgu=levha(0,0,PX,PY,(x,y)=>nokta(x,y,kaya(x,y)),koyu);
 const golgele=t=>{const c=R(koyu?'#060d18':'#0c1b2a');for(let x=0;x<t.w;x++){let y=t.h-1;while(y>=0&&!t.d[(y*t.w+x)*4+3])y--;if(y<0)continue;for(let j=1;j<11;j++)if(y+j<t.h)t.orts(x,y+j,c,.72*(1-j/11),4)}return t};
 // örtüden kopuk duran tek pikselleri siler
 const kopuk=t=>{for(let x=0;x<t.w;x++){let g=0,b=0;for(let y=0;y<t.h;y++){const i=(y*t.w+x)*4+3;if(t.d[i]){if(b)t.d[i]=0;g=1}else if(g)b=1}}return t};
 P.ust=golgele(kopuk(levha(0,0,PX,64,(x,y)=>y<0?null:ortu(x,y),koyu,{sar:0,rimUst:koyu?1e9:null,rimAz:.10,rimEsik:9,esik:.1,isik:.95})));
 P.ust_catlak=DE.camur(koyu);
 for(const[ad,yon,sx]of[['sol',1,0],['sag',-1,512]]){const w=DIS+IC,x0=yon>0?-DIS:-IC,ic=(x,y)=>{const u=yon>0?x+x0:-(x+x0);return u};
  const t=levha(x0,0,w,PY,(x,y)=>{const u=yon>0?x:-x-1,c=yanCik(y,sx,yon>0?1:2);if(u<c)return null;const q=nokta(x,y,kaya(x+sx,y)),du=u-c;q[0]-=du<11?(11-du)**2*.14:0;if(du<3)q[2]-=yon>0?.16:-.04;return q},koyu,{rimEsik:9});
  P[ad]=erit(t,(x,y)=>{const u=yon>0?x+x0:-(x+x0)-1;return kis((20+16*pnoise(y*9/PY,3,61+sx,999,9)+8*pnoise(y*31/PY,3,62+sx,999,31)-u)/7)})}
 // alt yüz: havada duran parçanın altı
 P.alt=erit(levha(0,-40,PX,40+DIS,(x,y)=>{const c=2+7*F(x,5,40,256,51,2)-9*Math.pow(N(x,7,21,256,52),3);if(y>=c-4)return null;const q=nokta(x,y,kaya(x,y+200)),d=c-4-y;q[0]-=d<10?(10-d)**2*.12:0;q[2]-=.12;return q},koyu,{rimEsik:9}),(x,y)=>kis((y-12-10*N(x,3,18,256,53))/8));
 // dudak: kül örtüsünün yar başından taşan ucu
 for(const[ad,yon]of[['dudak_sol',1],['dudak_sag',-1]])for(let v=0;v<3;v++){const w=DIS+22,x0=yon>0?-DIS:-22,ofs=v*300+90;const t=golgele(levha(x0,0,w,64,(x,y)=>{const u=yon>0?x:-x-1,uc=-9+hash(v,yon+3,8)*4;if(u<uc)return null;const e=u-uc,q=ortu(x+ofs,y,e<9?(9-e)**2*.055:0);if(!q)return null;const c=(12+4*hash(v,2,9))*Math.min(1,.45+e/16)+(N(x+ofs,y,6,5,77)-.5)*4;if(y>c+tepeY(x+ofs))return null;q[0]-=e<7?(7-e)**2*.2:0;return q},koyu,{sar:0,rimAz:.06,rimEsik:7,esik:.1,isik:.95}));P[ad+'_'+(v+1)]=erit(t,(x,y)=>{const u=yon>0?x+x0:-(x+x0)-1;return kis((17-u)/6)})}
 // iç köşe: yarın dibine yığılmış kül; duvarla zeminin birleşimini örter
 for(const[ad,yon]of[['kose_sol',1],['kose_sag',-1]])for(let v=0;v<2;v++){const w=84,h=44,t=new Tuval(w,h),en=52+v*16,by_=22+v*7;/* sol: duvar solda */const Hn=new Hacim(w,h,0,h-1,0);Hn.kabart((px,py)=>{const x=yon>0?px-8:w-1-px-8,y=py-14;const u=x/en;if(x<-7||u>1)return null;const hh=by_*Math.pow(1-Math.max(0,u),1.7)*(.8+.4*noise(x/13,v,7))+1.5;if(y>hh||y<-6-3*noise(x/8,v,3))return null;const d=hh-y;return[34+7*(1-Math.exp(-d/5))+(noise(x/11,y/6,8)-.5)*4-(y<0?(-y)*1.1:0),noise(x/4.6,y/3.4,v+70)>.85&&d>3?M.IS:M.KUL,(noise(x/19,y/6,9)-.5)*.5+(d<3?.22:-.04)]},0,0,w,h);const b=boya(Hn,{...ortakB(koyu,{sar:0,rimAz:.2,rimEsik:7,esik:.1,isik:.95})});t.d.set(b.d);P[ad+'_'+(v+1)]=erit(t,(x,y)=>kis(((yon>0?x:w-1-x)-1)/9))}
 return P}
let arka;
if(require.main===module){// kuru derenin parçaları dere.js'ten gelir (eski çatlak taban ve sarı duvar bırakıldı)
 arka=()=>({t:DE.kaydir(DE.duvar()),u:DE.dudak()});const z=Date.now(),AT={};// ortak yerleşim
 const yer={dolgu:[0,0],ust:[0,256],ust_catlak:[0,320],alt:[0,384],sol:[0,440],sag:[64,440]};let x=128,y=440;const L={};
 for(const[ad,k]of[['acik',0],['koyu',1]]){const P=takim(k),t=new Tuval(PX,704);x=128;y=440;for(const q in P){const p=P[q];let[a,b]=yer[q]||[x,y];if(!yer[q]){if(x+p.w>PX-4){x=128;y+=72;[a,b]=[x,y]}x+=p.w+4}L[q]=[a,b,p.w,p.h];for(let j=0;j<p.h;j++)for(let i=0;i<p.w;i++)for(let c=0;c<4;c++)t.d[((b+j)*PX+a+i)*4+c]=p.d[(j*p.w+i)*4+c]}t.yaz(`zemin/zemin_${ad}.png`)}
 const{t,u}=arka(),A=new Tuval(PX,304);for(const[p,b]of[[t,0],[u,260]])for(let i=0;i<p.d.length;i++)A.d[b*PX*4+i]=p.d[i];A.yaz('zemin/arka_yar.png');
 defter('zemin',{acik:'zemin/zemin_acik.png',koyu:'zemin/zemin_koyu.png',arka:'zemin/arka_yar.png',hucre:64,parca:L,arka_parca:{duvar:[0,0,PX,256],dudak:[0,260,PX,40]},arka_ust_satir:DE.UST_SATIR,kayma:{ust:[0,0],ust_catlak:[0,0],alt:[0,-40],sol:[-DIS,0],sag:[-IC,0],dudak_sol:[-DIS,0],dudak_sag:[-22,0],kose_sol:[-8,-29],kose_sag:[-76,-29],arka_dudak:[0,-14]}});console.log('zemin',Date.now()-z,'ms',L)}
