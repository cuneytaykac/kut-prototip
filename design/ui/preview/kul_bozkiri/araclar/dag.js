// Erlik'in demir dağı: birbirine kıvrılan iki boynuz, arasında tepeden dibe inen erimiş yarık.
// Ölçüler boya göre (1 = dağın boyu); aynı dağ her durakta yalnız büyüyerek çizilir.
const Q=require('./hacim.js');const{noise,fbm,hash,rng,kis,sm,icinde,Hacim,boya,MZ}=Q;
// dış yamaç köşeli (dövülmüş), iç yüz yumuşak (erimiş)
const SOLD=[[-1.16,-.03],[-.95,.045],[-.82,.06],[-.715,.165],[-.63,.185],[-.535,.335],[-.465,.365],[-.425,.50],[-.405,.665],[-.378,.745],[-.352,.66],[-.325,.575],[-.292,.60],[-.262,.735],[-.232,.79],[-.215,.905],[-.168,.965],[-.075,1.075]];
const SOLI=[[-.075,1.075],[-.098,1.0],[-.128,.91],[-.137,.82],[-.122,.72],[-.095,.62],[-.072,.52],[-.066,.42],[-.074,.33],[-.066,.24],[-.048,.16],[-.052,.08],[-.075,-.03]];
const SAGI=[[.08,-.03],[.062,.08],[.052,.16],[.062,.25],[.076,.34],[.066,.43],[.072,.52],[.098,.61],[.118,.69],[.118,.76],[.098,.83],[.055,.905]];
const SAGD=[[.055,.905],[.135,.865],[.178,.82],[.205,.71],[.262,.655],[.292,.525],[.322,.505],[.352,.565],[.378,.645],[.402,.56],[.425,.45],[.51,.375],[.565,.235],[.665,.195],[.735,.095],[.88,.065],[1.16,-.03]];
// koni: [x, y, sol eğim, sağ eğim, öne çıkış]
const TEPE=[[-.10,1.07,.36,.10,0],[-.378,.745,.38,.26,.05],[-.70,.18,1.2,1.0,.12],[-.235,.62,.24,.22,.12],[-.12,.36,.26,.14,.2],[-.36,.36,.34,.30,.17],[.075,.90,.08,.36,0],[.378,.645,.30,.42,.05],[.66,.20,.8,1.1,.12],[.21,.50,.2,.26,.12],[.125,.32,.12,.24,.2],[.42,.27,.34,.4,.17],[-.55,.24,.5,.5,.16]];
const zF=(x,y)=>{let z=-.3;for(let k=0;k<TEPE.length;k++){const[xa,ya,a,b,o]=TEPE[k],d=ya-y;if(d<-.03)continue;const dx=x-xa-(noise(d*4,k,9)-.5)*.12*d,u=dx/((dx<0?a:b)*Math.max(0,d)+.014),q=Math.abs(u);const v=o+d*.34*(1-q)-(q>1?(q-1)*.12:0)+.17*Math.max(0,d)*Math.max(0,.5-Math.abs(((u*1.45+hash(k,1,3))%1+1)%1-.5))*.8;if(v>z)z=v}return z};
// Delaunay (Bowyer-Watson)
function ucgenle(P){const n=P.length,S=[[-9,-9],[9,-9],[0,12]],A=P.concat(S);const cem=(a,b,c)=>{const[ax,ay]=A[a],[bx,by]=A[b],[cx,cy]=A[c],d=2*(ax*(by-cy)+bx*(cy-ay)+cx*(ay-by))||1e-12,p=ax*ax+ay*ay,q=bx*bx+by*by,r=cx*cx+cy*cy,x=(p*(by-cy)+q*(cy-ay)+r*(ay-by))/d,y=(p*(cx-bx)+q*(ax-cx)+r*(bx-ax))/d;return[a,b,c,x,y,(ax-x)**2+(ay-y)**2]};
 let T=[cem(n,n+1,n+2)];for(let i=0;i<n;i++){const[x,y]=P[i],kal=[],ken=new Map();for(const t of T){if((t[3]-x)**2+(t[4]-y)**2<t[5]){for(const[a,b]of[[t[0],t[1]],[t[1],t[2]],[t[2],t[0]]]){const k=a<b?a*99991+b:b*99991+a;ken.has(k)?ken.set(k,null):ken.set(k,[a,b])}}else kal.push(t)}for(const e of ken.values())if(e)kal.push(cem(e[0],e[1],i));T=kal}
 return T.filter(t=>t[0]<n&&t[1]<n&&t[2]<n)}
const yum=P=>{const Y=[];for(let i=0;i<P.length-1;i++){const a=P[Math.max(0,i-1)],b=P[i],c=P[i+1],d=P[Math.min(P.length-1,i+2)];for(let k=0;k<6;k++){const t=k/6,f=q=>.5*(2*b[q]+(c[q]-a[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(3*b[q]-a[q]-3*c[q]+d[q])*t**3);Y.push([f(0),f(1)])}}Y.push(P[P.length-1]);return Y};
const ic=(I,y)=>{for(let i=0;i<I.length-1;i++){const a=I[i],b=I[i+1];if((a[1]-y)*(b[1]-y)<=0&&a[1]!==b[1])return a[0]+(b[0]-a[0])*(y-a[1])/(b[1]-a[1])}return I[0][1]>I[1][1]===y>I[0][1]?I[0][0]:I[I.length-1][0]};
const sI=yum(SOLI),gI=yum(SAGI);
// mum gibi akmış sütunlar: [kenardan uzaklık, genişlik, üst, alt] ; y boyunca erimiş yüzden aşağı iner
const AKIS={s:[[.002,.015,1.05,.80],[.008,.021,1.0,.60],[.012,.022,.66,-.03],[.040,.017,.86,.505],[.046,.022,.56,.21],[.072,.019,.74,.40],[.080,.023,.48,.10],[.110,.019,.56,.265],[.116,.023,.34,-.02],[.150,.019,.40,.10],[.182,.018,.26,.03],[.045,.024,.22,-.03]],
 g:[[.002,.014,.89,.66],[.008,.021,.85,.48],[.012,.022,.56,-.03],[.040,.018,.77,.42],[.047,.022,.46,.15],[.076,.019,.66,.33],[.082,.023,.42,.04],[.114,.019,.50,.2],[.120,.023,.28,-.03],[.155,.019,.36,.06],[.186,.018,.2,.0],[.046,.024,.17,-.03]]};
// dipte donmuş demir ırmağı: [x,y,yarıçap] yolları
const IRMAK=[[[0,.085,.03],[-.01,.03,.05],[-.01,-.04,.075]],[[-.04,.06,.03],[-.12,.012,.034],[-.24,-.012,.03],[-.37,-.03,.022]],[[.04,.06,.03],[.13,.01,.034],[.25,-.012,.03],[.40,-.03,.022]],[[-.02,.05,.03],[-.09,-.02,.05]],[[.02,.05,.03],[.10,-.02,.05]]];
// yarığı aşan donmuş demir ipler: [ySol, ySağ, sarkma, kalınlık]
const IPL=[[.735,.625,.07,.0065],[.455,.49,.06,.0125],[.30,.215,.02,.0065]];
function dag(s){const w=2.42*s|0,h=1.16*s|0,H=new Hacim(w,h,w/2,h-Math.round(.03*s)),r=rng(4),buy=s>330;
 const pur=(P,k,g)=>{for(let n=0;n<k;n++){const Y=[];P.forEach((p,i)=>{Y.push(p);const q=P[i+1];if(q){const L=Math.hypot(q[0]-p[0],q[1]-p[1]);if(L<.02)return;const t=r(.3,.7),e=r(-1,1)*L*g;Y.push([p[0]+(q[0]-p[0])*t-(q[1]-p[1])/L*e,p[1]+(q[1]-p[1])*t+(q[0]-p[0])/L*e])}});P=Y;g*=.75}return P};
 const SD=pur(SOLD,buy?3:2,.09),GD=pur(SAGD,buy?3:2,.09),PS=SD.concat(sI),PG=gI.concat(GD);
 const nok=(n,ar,q)=>{const P=[];for(let k=0;k<n;k++){const y=Math.pow(r(),1.5)*1.1-.03,x=r(-1.16,1.16)*(1-.84*Math.max(0,y));const a=ar*(1-.42*y);if(P.every(p=>(p[0]-x)**2+(p[1]-y)**2>a*a))P.push([x,y])}return P.concat(q)};
 const kn=[...SD,...GD].filter((_,i)=>i%(buy?3:2)==0),kI=[...sI,...gI].filter((_,i)=>i%7==0);
 const ser=(P,Z,kay)=>{const G=new Hacim(w,h,H.ox,H.oy);for(const t of ucgenle(P)){const f=hash(t[0]*7+t[1],t[2],5);G.ucgen(...[0,1,2].map(k=>[P[t[k]][0]*s,P[t[k]][1]*s,Z(...P[t[k]])*s]),MZ.DEMIR,{al:()=>(f-.5)*kay})}return G};
 let G=ser(nok(5000,.088,kn.concat(kI)),zF,.26);
 if(buy){const E=G,oku=(x,y)=>{const X=Math.round(x*s+E.ox),Y=Math.round(E.oy-y*s),v=X<0||Y<0||X>=w||Y>=h?-1e9:E.z[Y*w+X];return v<-1e8?zF(x,y):v/s};G=ser(nok(14000,.036,kn),(x,y)=>oku(x,y)+(hash(x*9999,y*9999,2)-.5)*.013,.2)}
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=y*w+x;if(!G.m[i])continue;const X=(x+.5-H.ox)/s,Y=(H.oy-y)/s;if(!icinde(X<-.0?PS:PG,X,Y))continue;H.px(x,y,G.z[i],G.n[i*3],G.n[i*3+1],G.n[i*3+2],MZ.DEMIR,G.a[i])}
 // yarığın iç duvarı: arkada kalan, ışığı ilk alan erimiş yüz
 const duvar=(I,yon,en,ust)=>H.kabart((px,py)=>{const y=py/s,x=px/s;if(y>ust||y<-.03)return null;const u=(x-ic(I,y))*-yon,g=en*(.6+.55*noise(y*7,yon+3,2))*kis((ust-y)*6)*(1+.5*kis(.5-y));if(u<-.004||u>g)return null;return[(-.12-u*1.2+.012*Math.sin(u*300+noise(y*8,2,1)*4))*s,MZ.SUS,(noise(u*140,y*5,8)-.5)*.7-(u/g)*.2]},-.18*s,-.03*s,.18*s,1.05*s);
 duvar(sI,-1,.024,.93);duvar(gI,1,.03,.80);
 // mum akıntısı: sütunların yumuşak birleşimi
 const kk=.0045,A=(x,y,L,I,yon)=>{const e=ic(I,kis(y,-.03,yon<0?1.07:.9)),d=(e-x)*(yon<0?1:-1);if(d<-.02||d>.23)return 0;let t=0;L.forEach((q,k)=>{const[c0,g,a,b]=q;if(y>a||y<b-g*1.6)return;const c=c0+(noise(y*7,k*3,yon+4)-.5)*.014;let rr=g*Math.pow(sm(kis((a-y)/.2)),.55)*(.86+.3*noise(y*13,k,yon+9))*(1+.34*Math.exp(-(((y-b-g*.3)/.026)**2)));let dy=0;if(y<b)dy=(b-y)/1.4;const m=Math.hypot(d-c,dy)/rr;if(m<1)t+=Math.exp(rr*1.25*Math.sqrt(1-m*m)/kk)-1});return t?kk*Math.log(1+t):0};
 H.kabart((px,py)=>{const x=px/s,y=py/s,q=x<0?A(x,y,AKIS.s,sI,-1):A(x,y,AKIS.g,gI,1);if(q<.0025)return null;return[(zF(x,y)+q-.012)*s,MZ.IS,(noise(x*70,y*9,4)-.5)*.25]},-.32*s,-.03*s,.32*s,1.04*s);
 // donmuş demir ırmağı
 const par=[];for(const d of IRMAK)for(let i=0;i<d.length-1;i++)par.push([...d[i],...d[i+1]]);
 H.kabart((px,py)=>{const x=px/s,y=py/s;let t=0;for(const q of par){const dx=q[3]-q[0],dy=q[4]-q[1],k=kis(((x-q[0])*dx+(y-q[1])*dy)/(dx*dx+dy*dy)),rr=(q[2]+(q[5]-q[2])*k),m=Math.hypot(x-q[0]-dx*k,(y-q[1]-dy*k)*1.25)/rr;if(m<1)t+=Math.exp(rr*.9*Math.sqrt(1-m*m)/.01)-1}if(!t)return null;const v=.01*Math.log(1+t);return v<.004?null:[(.42-y*.8+v+.004*Math.sin(y*130+x*22+noise(x*9,y*12,2)*5))*s,MZ.IS,(noise(x*40,y*60,4)-.5)*.35]},-.46*s,-.03*s,.5*s,.14*s);
 for(const[a,b,sr,k]of IPL){let p=null;for(let i=0;i<=20;i++){const t=i/20,y=a+(b-a)*t-sr*2*t*(1-t),x0=ic(sI,a)-.014,x1=ic(gI,b)+.014,rr=Math.max(.5,k*(.55+3.2*Math.abs(t-.5)**2.2*2)*s*.62),c=[(x0+(x1-x0)*t)*s,y*s,-.03*s];if(p)H.boru(p,c,rr,rr,MZ.IS);p=c}
  for(const t of k>.008?[.3,.62]:[.45]){const y=a+(b-a)*t-sr*2*t*(1-t),x=(ic(sI,a)+(ic(gI,b)-ic(sI,a))*t)*s;const u=k*(t<.4?5.5:2.6);H.boru([x,y*s,-.03*s],[x+1,(y-u)*s,-.03*s],Math.max(.5,k*.22*s),Math.max(.6,k*.5*s),MZ.IS)}}
 H.ic={ust:[(ic(sI,.7)+ic(gI,.7))/2*s,.7*s],orta:[(ic(sI,.35)+ic(gI,.35))/2*s,.35*s],alt:[0,.1*s]};return H}
module.exports={dag,ucgenle};
if(require.main===module){// tek başına deneme
 const t=new Q.T();const path=require('path');const[S]=[process.argv[2]||'.'];
 const hv={H1:{gok:['#3d3561','#a25c72','#f0b076'],mz:{[MZ.DEMIR]:Q.mlz(['#14112a','#1f1a3b','#2e2650','#40335f','#56446e'],['#5d4266','#95586a','#d68a6c','#ffcf8c'],'#ffcf8e'),[MZ.SUS]:Q.mlz(['#6b3f5a','#a3565f','#d98360'],['#f0a066','#ffc47a','#ffe9ac'],'#fff0c0'),[MZ.IS]:Q.mlz(['#17132c','#282042','#3e3157','#574467'],['#84525f','#c97a63','#f7b375','#ffe0a0'],'#ffd896')},L:[.05,.45,-.6]},
  H2:{gok:['#6c7a6c','#b9a56c','#e6cc8c'],mz:{[MZ.DEMIR]:Q.mlz(['#13232a','#1c3239','#294349','#3a5654','#4e675e'],['#41544f','#5c6855','#84805a','#b39c62'],'#f0d897'),[MZ.SUS]:Q.mlz(['#1a2d34','#2c4346','#4a5a52'],['#7a7754','#b0975c','#e2c582'],'#f6e2a4'),[MZ.IS]:Q.mlz(['#15262c','#22393f','#355050','#4f665c'],['#4f6054','#7d7a58','#b09a62','#e6cb88'],'#fbeab2')},L:[-.75,.5,.32]}};
 for(const k in hv){const V=hv[k],g=Q.rampa(V.gok,30);for(let y=0;y<Q.H;y++)for(let x=0;x<Q.W;x++)t.koy(x,y,g[kis(Math.floor(y/700*29+Q.by(x,y)),0,29)]);
  for(const[s,x,y]of[[580,1140,700],[230,280,700]]){const H=dag(s);const z=boya(H,{L:V.L,mlz:V.mz,golge:140,rim:s>400?2:1,rimEsik:s*.03,gur:.3,yuz:s>400?1:0,lamba:k=='H1'?[{x:H.ic.orta[0],y:H.ic.orta[1],z:.14*s,r:.2*s,g:1.25},{x:H.ic.ust[0],y:H.ic.ust[1],z:.1*s,r:.16*s,g:1.1}]:[],aoR:[s*.01+2,s*.03,s*.07],ort:.38,dg:.8,isik:k=='H1'?1:.92});for(let j=0;j<z.h;j++)for(let i=0;i<z.w;i++){const q=(j*z.w+i)*4;if(z.d[q+3])t.koy(x-z.ox+i,y-z.oy+j,[z.d[q],z.d[q+1],z.d[q+2]])}}
  Q.pngYaz(path.join(S,`dag_${k}.png`),Q.W,Q.H,t.d)}}
