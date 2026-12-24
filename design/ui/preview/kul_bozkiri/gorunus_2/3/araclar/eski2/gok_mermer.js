// Gökyüzü: tek kural. Kül örtüsünün kalınlığı bir alan; ince yeri yırtılır, arkasından ışık gelir. Kıyı yanık altın, içi duman hacmi.
const{kis,sm,adim,kar,mod,hash,pn,karis,by,hex,RR}=require('./t.js');
const G=[.80,.45],N=(x,y,s)=>pn(x,y,0,0,s),fbm=(x,y,s,o)=>{let a=.5,t=0,n=0;for(let i=0;i<o;i++){t+=a*N(x,y,s+i*13);n+=a;a*=.52;x=x*2.03+7.1;y=y*2.03+3.7}return t/n};
const ORTU=RR('#34505b','#3c5a64','#46666e','#527378','#628282','#789088','#91a08b','#b0af87','#d2bb7e','#ecca82'),YANIK=RR('#fff6d6','#ffe7a6','#ffd27c','#efb566','#c99a63'),ARKA=RR('#fffbe6','#fff2c4','#ffe49c','#fbdb95','#f4d197','#e6cb9b','#d3c49c');
// yirtik: [x, y, yarı en, yarı boy, eğim, güç]; gunes: [x,y]
function alan(yir,gunes,hiz=9,T=7){return(x,y,t)=>{let yr=0;const kx=(pn(x/120,y/70,0,0,301)-.5)*120+(pn(x/37,y/24,0,0,302)-.5)*46,ky=(pn(x/140,y/60,0,0,303)-.5)*70+(pn(x/31,y/18,0,0,304)-.5)*26;for(const[a,b,rx,ry,e,g]of yir){const dx=x-a+kx,dy=y-b-dx*e+ky,q=1-(Math.abs(dx/rx)**1.25+Math.abs(dy/ry)**1.45)**.8;if(q>-1)yr=Math.max(yr,g*(q>0?q*(1.6-.6*q):q*.20))}
 const f=X=>{const wx=X/330,wy=y/112,w1=fbm(wx*.9+3,wy*.9+9,71,2)-.5,w2=fbm(wx*.9+31,wy*.9+5,72,2)-.5,ax=wx+w1*.60,ay=wy+w2*.60;let a=.5,t=0,n=0,X_=ax,Y_=ay;for(let i=0;i<5;i++){const q=N(X_,Y_,11+i*13),b=i?kar(1-Math.abs(q*2-1),q,.62):q;t+=a*b;n+=a;a*=.44;X_=X_*2.05+7.1;Y_=Y_*2.05+3.7}return t/n-.04};let v;if(t===0)v=f(x);else{const w=t/T,a=f(x-hiz*t)-.5,b=f(x-hiz*(t-T))-.5;v=.5+(a*(1-w)+b*w)/Math.sqrt(w*w+(1-w)*(1-w))}const V=(v-.5)*3.5+.74-yr*1.24+(yr<=0?.22:.22*Math.max(0,1-yr*7))+(yr>0?1.15*Math.max(0,cf(t=>pn((x-t*hiz)/170+y/46,(y-x*.10)/13,0,0,307)*.72+pn((x-t*hiz)/50,y/7,0,0,308)*.28,t)-.60)*Math.min(1,yr*5):0);const ku=kis((.12-yr)/.08),Y=V<.34?.13+.21*Math.exp((V-.34)/.34):V;return[kar(V,Y,ku),yr]}}
const ISI=RR('#fffdf0','#fff6d3','#ffeab2','#fddb93','#f3c678','#dcac66','#bf9a68','#9c8d6e','#7d8478');
const TT=7,cf=(f,t)=>{if(!t)return f(0);const w=t/TT;return .5+((f(t)-.5)*(1-w)+(f(t-TT)-.5)*w)/Math.sqrt(w*w+(1-w)*(1-w))};
// sakin: [[x,y,yarı en,yarı boy],...] karakterlerin arkası; orada örtü neredeyse düz
function gok(yir,gunes,W,ust,alt,o,t=0,sakin=[]){const A=alan(yir,gunes),H=alt-ust,w=Math.ceil(W/o),h=Math.ceil(H/o),PD=Math.ceil(20/o),gw=w+PD*2,gh=h+PD*2,d=new Float32Array(gw*gh);for(let j=0;j<gh;j++)for(let i=0;i<gw;i++)d[j*gw+i]=A((i-PD)*o,ust+(j-PD)*o,t)[0];
 const D=(i,j)=>d[(j+PD)*gw+i+PD],c=new Float32Array(w*h*3);for(let j=0;j<h;j++)for(let i=0;i<w;i++){const x=i*o,y=ust+j*o,v=D(i,j),k=Math.max(1,8/o|0),K=Math.max(1,20/o|0),sx=gunes[0]-x,sy=gunes[1]-y,L=Math.hypot(sx,sy)||1,ya=Math.exp(-L/520),dz=by(i,j)-.5;
  // yakın eğim: yırtık dudağı; geniş eğim: bulutun hacmi
  const gx=D(i+k,j)-D(i-k,j),gy=D(i,j+k)-D(i,j-k),yon=-(gx*sx+gy*sy)/L/(Math.hypot(gx,gy)+.02),T0=kar(.66,.20,sm(kis(.5+.75*yon)))+(1-ya)*.05;let r;
  if(v<0){// arkadaki uzak bulut: ortası parlar, öndeki örtünün dibinde kararır; güneşten uzak yırtık daha soluk
   const dr=-v,g=cf(t=>pn((x-t*5)/150+y/80,y/26,0,0,401)*.62+pn((x-t*5)/52,y/12,0,0,402)*.38,t),q0=kis(Math.min(.34,L/2300)+.20*Math.exp(-dr/.42)+(g-.5)*.32*(1-.55*ya)-.05,0,.8),q=kar(q0,T0,Math.exp(-dr/.12));r=ISI[kis(Math.floor(q*9+dz*.9),0,6)]}
  else{const GX=D(i+K,j)-D(i-K,j),GY=D(i,j+K)-D(i,j-K),is=-(GX*sx+GY*sy)/L,al=-GY;let S=1;for(const[a,b,rx,ry]of sakin){const q=1-Math.hypot((x-a)/rx,(y-b)/ry);if(q>0)S=Math.min(S,1-.78*sm(kis(q*1.8)))}
   let u=.37+S*(kis(is*.9,-.4,.5)*(.10+.26*ya)+kis(al*.8,-.3,.3)*.13-kis((v-.45)*.26,-.02,.12))+ya*.32+(y-ust)/H*.09+(1-S)*.11;r=ORTU[kis(Math.floor(u*10+dz*.9),0,9)];
   // ince yer ışığı geçirir: güneşe bakan kıyı yanar, öteki kıyı kalın ve koyu kalır
   const ka=Math.exp(-v/(.10+.10*ya)),q=kis(.42+.58*yon),is2=ka*(.30+.70*q)*(.62+.45*ya);if(is2>.06){const n=kis(Math.floor((T0+(1-ka)*1.05)*9+dz*.9),1,8);r=karis(r,ISI[n],Math.round(kis(ka*(.45+.75*q)*1.35)*10)/10)}else if(q<.35&&v<.5)r=karis(r,ORTU[1],Math.round((.35-q)*Math.exp(-v/.22)*1.1*8)/8)}
  const n=(j*w+i)*3;c[n]=r[0];c[n+1]=r[1];c[n+2]=r[2]}return{c,w,h,o,ust}}
module.exports={gok,ORTU};
