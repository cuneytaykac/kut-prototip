// Gökyüzü: tek kural. Kül örtüsünün kalınlığı bir alan; ince yeri yırtılır, arkasından ışık gelir. Kıyı yanık altın, içi duman hacmi.
const{kis,sm,adim,kar,mod,hash,pn,karis,by,hex,RR}=require('./t.js');
const G=[.80,.45],N=(x,y,s)=>pn(x,y,0,0,s),fbm=(x,y,s,o)=>{let a=.5,t=0,n=0;for(let i=0;i<o;i++){t+=a*N(x,y,s+i*13);n+=a;a*=.52;x=x*2.03+7.1;y=y*2.03+3.7}return t/n};
const ORTU=RR('#2f4a56','#375661','#41636c','#4d7177','#5e8082','#759088','#91a08b','#b2b087','#d5bd7e','#f0cd82'),YANIK=RR('#fff6d6','#ffe7a6','#ffd27c','#efb566','#c99a63'),ARKA=RR('#fffbe6','#fff2c4','#ffe49c','#fbdb95','#f4d197','#e6cb9b','#d3c49c');
// yirtik: [x, y, yarı en, yarı boy, eğim, güç]; gunes: [x,y]
function alan(yir,gunes,hiz=9,T=7){return(x,y,t)=>{let yr=0;const kx=(pn(x/120,y/70,0,0,301)-.5)*120+(pn(x/37,y/24,0,0,302)-.5)*46,ky=(pn(x/140,y/60,0,0,303)-.5)*70+(pn(x/31,y/18,0,0,304)-.5)*26;for(const[a,b,rx,ry,e,g]of yir){const dx=x-a+kx,dy=y-b-dx*e+ky,q=1-Math.hypot(dx/rx,dy/ry);if(q>-1)yr=Math.max(yr,g*(q>0?q*(1.6-.6*q):q*.20))}
 const f=X=>{const wx=X/330,wy=y/112,w1=fbm(wx*.9+3,wy*.9+9,71,2)-.5,w2=fbm(wx*.9+31,wy*.9+5,72,2)-.5,ax=wx+w1*.75,ay=wy+w2*.75;let a=.5,t=0,n=0,X_=ax,Y_=ay;for(let i=0;i<5;i++){const q=N(X_,Y_,11+i*13),b=i?1-Math.abs(q*2-1):q;t+=a*b;n+=a;a*=.44;X_=X_*2.05+7.1;Y_=Y_*2.05+3.7}return t/n-.04};let v;if(t===0)v=f(x);else{const w=t/T,a=f(x-hiz*t)-.5,b=f(x-hiz*(t-T))-.5;v=.5+(a*(1-w)+b*w)/Math.sqrt(w*w+(1-w)*(1-w))}const V=(v-.5)*3.5+.74-yr*1.24+(yr<=0?.22:.22*Math.max(0,1-yr*7));const ku=kis((.12-yr)/.08),Y=V<.34?.13+.21*Math.exp((V-.34)/.34):V;return[kar(V,Y,ku),yr]}}
function gok(yir,gunes,W,ust,alt,o,t=0){const A=alan(yir,gunes),H=alt-ust,w=Math.ceil(W/o),h=Math.ceil(H/o),d=new Float32Array((w+4)*(h+4)),gw=w+4;for(let j=0;j<h+4;j++)for(let i=0;i<gw;i++)d[j*gw+i]=A((i-1)*o,ust+(j-1)*o,t)[0];
 const c=new Float32Array(w*h*3),acik=new Uint8Array(w*h);for(let j=0;j<h;j++)for(let i=0;i<w;i++){const x=i*o,y=ust+j*o,v=d[(j+1)*gw+i+1],k=Math.max(1,8/o|0),gx=(d[(j+1)*gw+Math.min(gw-1,i+1+k)]-d[(j+1)*gw+Math.max(0,i+1-k)]),gy=(d[Math.min(h+3,j+1+k)*gw+i+1]-d[Math.max(0,j+1-k)*gw+i+1]);
  const sx=gunes[0]-x,sy=gunes[1]-y,L=Math.hypot(sx,sy)||1,ya=Math.exp(-L/520),dz=(by(i,j)-.5);let r;
  if(v<0){const tf=t=>pn((x-t*9)/130+y/60,y/11,0,0,401)*.6+pn((x-t*9)/48,y/6,0,0,402)*.4,w=t/7,tl=t?.5+((tf(t)-.5)*(1-w)+(tf(t-7)-.5)*w)/Math.sqrt(w*w+(1-w)*(1-w)):tf(0),q=kis(L/1500+(-v<.10?.08:0)+(tl>.56?.17:tl>.50?.08:0)*(L>150?1:.4)+dz*.08);r=ARKA[Math.min(6,q*7|0)];acik[j*w+i]=1}
  else if(v<.075+.05*ya){const q=kis(v/(.075+.05*ya)*(.62+.6*(1-ya))+dz*.14);r=YANIK[Math.min(4,q*5|0)]}
  else{const is=-(gx*sx+gy*sy)/L*(9/(k*o/2)),al=-gy*(4.5/(k*o/2));let u=.27+kis(is,-.5,.6)*(.18+.34*ya)+kis(al,-.3,.3)*.17+ya*.34-kis((v-.45)*.30,0,.20)+(y-ust)/H*.10;u+=.24*Math.exp(-(v-.09)/.09)*(.35+ya);r=ORTU[kis(Math.floor(u*10+dz*.8),0,9)]}
  const n=(j*w+i)*3;c[n]=r[0];c[n+1]=r[1];c[n+2]=r[2]}return{c,w,h,o,ust}}
module.exports={gok,ORTU,ARKA};
