// node yer.js : koyu petrol yar. İri kaya kütleleri, aralarında toprak cepleri ve eğik yarıklar; 2048x1024'te bir döner, yatay şerit yok.
const O=require('./ortak.js'),{noise,rng,kis,sm,karis,R,by,mlz,boya,Hacim,MZ:M,Tuval,pnoise,karo,mod,hash}=O,PL=require('./palet.js');
const PX=2048,PY=1024,{N,F}=karo(PX,PY),MZL={[M.TAS]:mlz(PL.petrol.g,PL.petrol.i,PL.petrol.k,PL.petrol.c),[M.TOPRAK]:mlz(PL.toprak.g,PL.toprak.i,PL.toprak.k,PL.toprak.c),[M.KUL]:mlz(PL.kabuk.g,PL.kabuk.i,PL.kabuk.k,PL.kabuk.c),[M.IP]:mlz(PL.cim.g,PL.cim.i,PL.cim.k,PL.cim.c),[M.IS]:mlz(PL.yan.g,PL.yan.i,PL.yan.k,PL.yan.c)};
const AY=(ek={})=>({L:PL.ISIK,mlz:MZL,rim:2,rimEsik:11,rimAz:.42,sar:1,yuz:1,gur:.3,dg:.6,ort:.40,dolgu:[-.45,.55,.55],golge:90,isik:.92,esik:.36,aoR:[3,9,20,38],...ek});
// kırık yüzlü kaya: dağın diliyle aynı. Torus üstünde nokta serpilir, üçgenlenir, her üçgen tek düzlemdir.
const {ucgenle}=require('./dag.js');
const KY=(()=>{const Z=new Float32Array(PX*PY).fill(-1e6),A=new Float32Array(PX*PY),r=rng(77),P=[];
 const kol=(x,y)=>F(x,y,300,760,3,2);// dikey payandalar
 const yuk=(x,y)=>{const k=kol(x,y),ri=1-Math.abs(2*k-1);const s=y+(F(x,y,420,300,9,2)-.5)*260+Math.round(k*7)*57,ar=256,q=mod(s,ar)/ar;// kırık çıkıntılar: her payandada başka yükseklikte
  return 78*ri*ri+40*F(x,y,170,250,5,2)+(q<.13?q/.13:Math.pow(1-(q-.13)/.87,1.5))*54+(hash(mod(Math.round(x),PX),mod(Math.round(y),PY),6)-.5)*17};
 // yer yer sık (küçük kırık), çoğu yerde iri
 for(let k=0;k<14000&&P.length<900;k++){const x=r(0,PX),y=r(0,PY),a=F(x,y,330,260,15,2)>.63?40:F(x,y,330,260,15,2)>.54?66:108;let ok=1;for(const p of P){let dx=Math.abs(p[0]-x),dy=Math.abs(p[1]-y);if(dx>PX/2)dx=PX-dx;if(dy>PY/2)dy=PY-dy;const m=Math.min(a,p[2]*1.0);if(dx*dx*1.5+dy*dy*.72<m*m){ok=0;break}}if(ok)P.push([x,y,a])}
 const pay=260,Q=[];for(const[x,y]of P)for(const i of[-1,0,1])for(const j of[-1,0,1]){const X=x+i*PX,Y=y+j*PY;if(X>-pay&&X<PX+pay&&Y>-pay&&Y<PY+pay)Q.push([X/1024-1,Y/1024-.5,X,Y,yuk(x,y),mod(Math.round(x)*7+Math.round(y)*13,9973)])}
 const T=ucgenle(Q.map(q=>[q[0],q[1]])),K=[];
 for(const t of T){const[p,q,s]=[Q[t[0]],Q[t[1]],Q[t[2]]],d=(q[2]-p[2])*(s[3]-p[3])-(s[2]-p[2])*(q[3]-p[3]);if(Math.abs(d)<1)continue;const al=(hash(p[5]+q[5]+s[5],3,8)-.5)*.30;const x0=Math.max(0,Math.floor(Math.min(p[2],q[2],s[2]))),x1=Math.min(PX-1,Math.ceil(Math.max(p[2],q[2],s[2]))),y0=Math.max(0,Math.floor(Math.min(p[3],q[3],s[3]))),y1=Math.min(PY-1,Math.ceil(Math.max(p[3],q[3],s[3])));
  for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++){const b=((x-p[2])*(s[3]-p[3])-(s[2]-p[2])*(y-p[3]))/d,c=((q[2]-p[2])*(y-p[3])-(x-p[2])*(q[3]-p[3]))/d;if(b<-.001||c<-.001||b+c>1.001)continue;Z[y*PX+x]=p[4]*(1-b-c)+q[4]*b+s[4]*c;A[y*PX+x]=al}
  for(const[u,v]of[[p,q],[q,s],[s,p]])K.push([u,v])}
 // derin yarıklar: üçgen kenarları boyunca aşağı yürür, ucu incelir
 const kom=new Map(),ad=q=>q[2]+','+q[3];for(const[u,v]of K){for(const[a,b]of[[u,v],[v,u]]){if(!kom.has(ad(a)))kom.set(ad(a),[]);kom.get(ad(a)).push(b)}}
 const Y=new Float32Array(PX*PY);const ic=Q.filter(q=>q[2]>=0&&q[2]<PX&&q[3]>=0&&q[3]<PY),yer=new Map();for(const q of ic)yer.set(q[5],q);
 for(let k=0;k<22;k++){let q=ic[r(0,ic.length)|0],ox=0,oy=0,yon=r(-.35,.35);const n=3+r(0,4)|0,yol=[[q[2],q[3]]];for(let a=0;a<n;a++){let en=null,b=-9;for(const w of kom.get(ad(q))||[]){const dx=w[2]-q[2],dy=w[3]-q[3],L=Math.hypot(dx,dy),pu=dy/L-Math.abs(dx/L-yon)*.9;if(pu>b){b=pu;en=w}}if(!en||b<.1)break;ox+=en[2]-q[2];oy+=en[3]-q[3];yol.push([yol[0][0]+ox,yol[0][1]+oy]);const z=yer.get(en[5]);if(!z)break;q=z}
  const kal=r(2.2,5.5),L=[];yol.forEach((p,i)=>{const w=yol[i+1];if(!w)return;const n=4,dx=w[0]-p[0],dy=w[1]-p[1],u=Math.hypot(dx,dy)||1;for(let t=0;t<n;t++){const e=t?r(-.07,.07)*u:0;L.push([p[0]+dx*t/n-dy/u*e,p[1]+dy*t/n+dx/u*e])}});if(yol.length<2)continue;L.push(yol[yol.length-1]);
  for(let i=0;i<L.length-1;i++){const[p,w]=[L[i],L[i+1]],dl=Math.hypot(w[0]-p[0],w[1]-p[1]),N_=Math.ceil(dl*2);for(let t=0;t<N_;t++){const u=(i+t/N_)/(L.length-1),kk=Math.max(.6,kal*Math.min(1,u*6)*(1-u)**.8),X=p[0]+(w[0]-p[0])*t/N_,Yy=p[1]+(w[1]-p[1])*t/N_;for(let j=-Math.ceil(kk);j<=kk;j++){const q=Math.abs(j)/kk;if(q<=1){const I=mod(Math.round(Yy),PY)*PX+mod(Math.round(X+j),PX);Y[I]=1}}}}}
 return{Z,A,Y,n:P.length}})();
// yüzler çizgi gibi düz durmasın diye bakılan nokta hafif oynatılır; üstünde eğik katman izleri ve kökler
const kaya=(X,Y)=>{const x=X+(F(X,Y,86,70,61,3)-.5)*46+(N(X,Y,16,12,62)-.5)*7,y=Y+(F(X,Y,78,96,63,3)-.5)*46+(N(X,Y,13,16,64)-.5)*7;
 const i=mod(Math.floor(y),PY)*PX+mod(Math.floor(x),PX),y0=KY.Y[mod(Math.floor(Y),PY)*PX+mod(Math.floor(X),PX)];
 const s=Y+X*.5+(F(X,Y,640,300,65,3)-.5)*210,q=mod(s,256),kk=N(X,Y,230,130,66);let z=KY.Z[i]*.66+(N(X,Y,34,20,26)-.5)*1.5-y0*13,a=KY.A[i]*.75+(F(X,Y,520,360,21,2)-.5)*.44-y0*.6;
 if(kk>.42){const g=(kk-.42)/.58;z+=(q<26?(1-q/26):0)*9*Math.min(1,g*2.4);if(q>256-2-g*7)a-=.40}
 return[z,M.TAS,a]};
function levha(x0,y0,w,h,f,ek,pay=48){const W=w+2*pay,HH=h+2*pay,Hn=new Hacim(W,HH,0,HH-1,0);Hn.kabart((px,py)=>f(px-pay+x0,HH-1-py-pay+y0),0,0,W,HH);const b=boya(Hn,{...AY(ek),tx:mod(x0-pay,2048),ty:mod(y0-pay,1024)}),t=new Tuval(w,h);for(let y=0;y<h;y++)for(let x=0;x<w;x++){const s=((y+pay)*W+x+pay)*4,q=(y*w+x)*4;for(let k=0;k<4;k++)t.d[q+k]=b.d[s+k]}return t}
const nokta=(x,y,k=0)=>{const q=kaya(x,y);return[40+q[0]-k,q[1],q[2]]};
const erit=(t,u)=>{for(let y=0;y<t.h;y++)for(let x=0;x<t.w;x++){const v=u(x,y);if(v<by(x,y))t.d[(y*t.w+x)*4+3]=0}return t};
// ---- basılan üst kabuk: beyaza yakın kül; altı düzensiz sarkar, altına kesin gölge düşer
// Üst kenar üç malzeme: çoğu kuru saman, üstünde yer yer dökülmüş ince kül, arada yanık kara iz
const tepeY=x=>1.1+(N(x,40,60,1024,40)-.5)*2.2,kal=x=>8+7*N(x,1,60,1024,17)+15*Math.pow(N(x,3,7,1024,19),4);
const kulK=x=>kis((F(x,41,170,1024,71,3)-.505)*46,-3,8.5)+(N(x,42,11,1024,72)-.5)*2.6,yanik=x=>kis((F(x,95,150,1024,73,3)-.60)*16);
const ortu=(x,d)=>{const y0=tepeY(x),c=kal(x);d-=y0;if(d<0||d>c)return null;const k=kulK(x);
 if(d<k&&k>1)return[62+3*(1-Math.exp(-d/2)),M.KUL,(N(x,d,26,6,8)-.5)*.34+(d<1.6?.5:.12)-d/k*.22];
 const tel=N(x*1+d*.5,3,3,1024,81)*.6+N(x+d*.8,5,6,1024,82)*.4,yn=yanik(x)>by(x,d)*.8+.1;return[58-Math.max(0,d-c*.55)*.9+(tel-.5)*4.5,yn?M.IS:M.IP,(tel-.5)*1.05+(d<2?.42:.1)-d/c*.55]};
const golgele=(t,g=20,c0='#051820',k=.74)=>{const c=R(c0);for(let x=0;x<t.w;x++){let y=t.h-1;while(y>=0&&!t.d[(y*t.w+x)*4+3])y--;if(y<0)continue;const G=g*(.7+.6*noise(x/30,2,6));for(let j=1;j<G;j++)if(y+j<t.h)t.orts(x,y+j,c,k*(1-j/G),7)}return t};
const UA={sar:0,rimAz:-1,rimEsik:5,esik:.05,isik:1.05,ort:.62,ao:.5};
const kok=(t,n,s,ust)=>{const r=rng(s),c=['#0a2833','#5e7a62','#93a174'].map(R);for(let k=0;k<n;k++){let x=r(0,t.w),y=ust(x),L=r(8,30),w=r()<.3?2:1,e=r(-.25,.25);for(let q=0;q<L;q++){x+=e+Math.sin(q*.3+k)*.35;const X=mod(x,t.w);t.ort(X+w,y+q,c[0],.8);for(let j=0;j<w;j++)t.ort(X+j,y+q,q<L*.3?c[1]:c[2],1-q/L*.5)}}return t};
const ust=(catlak)=>{const t=golgele(levha(0,0,PX,64,(x,y)=>y<0?null:ortu(x,y),UA));kok(t,90,5,x=>tepeY(x)+kal(x)-2);
 if(catlak){const r=rng(3),c=R('#0b2c38');for(let k=0;k<64;k++){let x=k*32+r(-9,9),y=1,e=r(-.7,.7);const L=r(12,24);for(let q=0;q<L;q++){for(let j=0;j<(q<5?3:2);j++)t.ort(mod(x+j,PX),y+q,c,.95);x+=e+r(-1,1)}}}return t};
// yan yüz: iri girinti çıkıntı; ışık soldan geldiği için sol yüzde açık kenar, sağ yüzde koyu
const DIS=12,IC=44,cik=(y,i)=>kis((pnoise(y*5/PY,i,4,5)-.5)*20+(pnoise(y*13/PY,i,5,13)-.5)*11+(pnoise(y*47/PY,i,3,47)-.5)*4,-4,12);
const yan=(yon,sx)=>{const w=DIS+IC,x0=yon>0?-DIS:-IC,t=levha(x0,0,w,PY,(x,y)=>{const u=yon>0?x:-x-1,c=cik(mod(y,PY),yon>0?1:2);if(u<c)return null;const q=nokta(x+sx,y),d=u-c;q[0]-=d<14?(14-d)**2*.13:0;q[2]+=yon>0?(d<16?.10:0):(d<22?-.16*(1-d/22):0);return q},{rimEsik:9,rimAz:yon>0?.12:.6});return erit(t,(x,y)=>{const u=yon>0?x+x0:-(x+x0)-1;return kis((22+14*pnoise(y*9/PY,3,61+sx,9)-u)/9)})};
const alt=()=>{const t=new Tuval(PX,52),c=R('#06191f'),dk=x=>{const q=mod(x,PX);return 34+11*F(q,5,90,1024,51,2)+9*N(q,7,17,1024,52)};for(let x=0;x<PX;x++)for(let y=0;y<dk(x);y++){const q=kis((y-4)/34);if(q*.92>by(x,y)*.999)t.koy(x,y,c)}return t};
const dudak=(yon,v)=>{const w=34,x0=yon>0?-DIS:-22,ofs=v*300+90;return erit(golgele(levha(x0,0,w,64,(x,y)=>{const u=yon>0?x:-x-1,uc=-10+hash(v,yon+3,8)*4;if(u<uc)return null;const e=u-uc,q=ortu(x+ofs,y-(e<7?(7-e)**2*.07:0));if(!q||y>tepeY(x+ofs)+(12+5*hash(v,2,9))*Math.min(1,.5+e/14))return null;return q},UA),16),(x,y)=>{const u=yon>0?x+x0:-(x+x0)-1;return kis((17-u)/6)})};
// duvar dibine yığılmış kül
const yigin=(yon,v)=>{const w=84,h=44,en=54+v*15,bo=20+v*7,Hn=new Hacim(w,h,0,h-1,0);Hn.kabart((px,py)=>{const x=yon>0?px-8:w-1-px-8,y=py-14,u=x/en;if(x<-7||u>1)return null;const hh=bo*Math.pow(1-Math.max(0,u),1.8)*(.85+.3*noise(x/20,v,7))+1.5*(1-Math.max(0,u));if(y>hh||y<-5*(1-u*u))return null;const d=hh-y;return[60+7*(1-Math.exp(-d/5))-(y<0?-y*1.1:0),M.KUL,(noise(x/24,y/8,9)-.5)*.3+(d<3?.5:.05)-d/bo*.35]},0,0,w,h);const b=boya(Hn,{...AY(UA)}),t=new Tuval(w,h);t.d.set(b.d);return t};
const altlik=(ad,G,D,uc,s)=>{const P=26,W=G+2*P,Hh=78+D,rn=(y,k)=>(N(y*7+k*311,k*97+s*41,64,64,31)-.5);
 // her yan için basamaklı kırık çizgi: üstte bloktan biraz taşar, altta gövde genişliğine iner
 const yanx=k=>{const r=rng(s*7+k),B=[[0,G/2+5],[22,G/2+4+r(0,5)],[30,G/2+3+r(0,3)],[48,G/2+4+r(0,6)],[55,G/2+3],[74,G/2+4+r(0,4)]];let y=80;while(y<78+D){const q=(y-80)/D,h=G/2-(G/2-uc)*Math.pow(q,.6);B.push([y,h+r(-6,7)]);B.push([y+r(3,8),h-r(5,17)]);y+=r(11,20)}B.push([999,uc-10]);return yy=>{for(let i=1;i<B.length;i++)if(yy<=B[i][0]){const[a,b]=[B[i-1],B[i]];return a[1]+(b[1]-a[1])*(yy-a[0])/(b[0]-a[0])}return 0}};
 const L=yanx(1),R_=yanx(2),dip=x=>78+D-14*Math.abs(N(x+s*90,3,26,1024,33)-.5)*2-D*.86*Math.pow(Math.min(1,Math.abs(x)/(G/2)),1.5);
 const t=levha(0,0,W,Hh,(px,y)=>{const x=px-W/2,k=x<0?L(y):R_(y);if(y<0||Math.abs(x)>k||y>dip(x))return null;const e=Math.min(k-Math.abs(x),(dip(x)-y)*1.1),q=nokta(px+s*431,y+s*173);q[0]-=e<13?(13-e)**2*.11:0;q[2]+=(x<0&&k-Math.abs(x)<9?.14:0)-(x>0&&k-x<16?.16:0)-.30*Math.max(0,(y-34)/(44+D));return q},{sar:0,rimEsik:9,rimAz:.3});
 return erit(t,(x,y)=>kis((y-15-9*N(x,5,22,1024,54))/9))};
const kay=(t,ad)=>t.yaz(ad+'.png'),kop=(t,g)=>{const y=new Tuval(t.w,t.h);const k=R('#06151e');for(let i=0;i<t.d.length;i+=4){for(let c=0;c<3;c++)y.d[i+c]=t.d[i+c]*(1-g)*.62+k[c]*g;y.d[i+3]=t.d[i+3]}return y};
const is={govde(){const t=levha(0,0,PX,PY,(x,y)=>nokta(x,y),{});kay(t,'ground_body');kay(kop(t,.30),'ground_body_dark')},
 kenar(){for(const[ad,y,s]of[['left',1,0],['right',-1,700]]){const t=yan(y,s);kay(t,'ground_'+ad);kay(kop(t,.30),`ground_${ad}_dark`)}kay(alt(),'ground_bottom');kay(ust(0),'ground_top');kay(ust(1),'ground_cracked');for(let v=0;v<3;v++){kay(dudak(1,v),'ground_lip_left_'+(v+1));kay(dudak(-1,v),'ground_lip_right_'+(v+1))}kay(altlik('',256,84,46,1),'altlik_4');kay(altlik('',256,24,96,4),'altlik_4b');kay(altlik('',192,72,44,2),'altlik_3');kay(altlik('',128,46,30,3),'altlik_2');for(let v=0;v<2;v++){kay(yigin(1,v),'ground_heap_left_'+(v+1));kay(yigin(-1,v),'ground_heap_right_'+(v+1))}}};
module.exports={kaya,AY,MZL,levha,nokta};
if(require.main===module)for(const k of process.argv.slice(2).length?process.argv.slice(2):Object.keys(is)){const z=Date.now();is[k]();console.log(k,Date.now()-z,'ms')}
