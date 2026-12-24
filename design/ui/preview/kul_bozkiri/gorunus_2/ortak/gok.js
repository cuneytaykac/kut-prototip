// Gök, güneş ve ışınları, ince yüksek bulut, ovaya düşen ışık. node gok.js <1|3>
const{kis,sm,adim,kar,mod,hash,rng,karo,pn,karis,by,ton,ara,T,hex}=require('./t.js');const no=process.argv[2]||'1',C=require(`./renk_${no}.js`).gok,CIK=`${__dirname}/../${no}/steppe/`,Y=(a,t)=>t.yaz(CIK+a+'.png');
const gecis=(D,v)=>{for(let i=0;i<D.length-1;i++)if(v<=D[i+1][0]||i===D.length-2)return karis(D[i][1],D[i+1][1],kis((v-D[i][0])/(D[i+1][0]-D[i][0])))};
if(!C.govde){const t=new T(1920,1200);for(let y=0;y<1200;y++)for(let x=0;x<1920;x++){const v=(y-224+(by(x,y)-.5)*22)/600;const q=Math.round(v*46)/46;t.koy(x,y,gecis(C.gecis,q))}Y('sky',t)}
if(C.gunesYer){// güneş: dağın boynuzları arasında, ışınlar ondan açılır
 const W=1500,H=1000,cx=C.gunesYer[0],cy=C.gunesYer[1],t=new T(W,H),{N}=karo(0,0);for(let y=0;y<H;y++)for(let x=0;x<W;x++){const dx=x-cx,dy=y-cy,d=Math.hypot(dx,dy),a=Math.atan2(dy,dx),kn=adim(0,120,Math.min(x,W-1-x))*adim(0,120,Math.min(y,H-1-y));let i=C.hale*Math.exp(-d/150)+C.hale*.62*Math.exp(-d/420);
  const A=(a+Math.PI)/6.2832;const is=adim(.50,.80,pn(A*46,1,46,0,5)*.65+pn(A*120,2,120,0,6)*.35)*adim(60,170,d)*Math.exp(-d/520)*(1-.8*adim(-40,150,dy));i+=is*C.isin;i=kis(i*kn);const q=Math.round((i+(by(x,y)-.5)*.045)*30)/30;if(q>0)t.koy(x,y,karis(C.haleRenk[1],C.haleRenk[0],kis(i*1.1)),q);
  if(d<C.r)t.koy(x,y,d<C.r-3?C.disk[0]:C.disk[1]);else if(d<C.r+7)t.koy(x,y,C.disk[1],.5)}Y('sun',t)}
{// ince yüksek bulutlar: yatık, rüzgârla çekilmiş teller; altları güneşten renkli
 const W=3840,H=690,t=new T(W,H),{N,F}=karo(W,0);for(let y=0;y<H;y++)for(let x=0;x<W;x++){const e=y+(x*.0)+(N(x,9,900,9,1)-.5)*150+(N(x,9,300,9,2)-.5)*40,v=F(x,e,640,30,11,4),b=N(x,e,900,170,21),f=(v-.5)*2.6+(b-.56)*2.2,al=kis(f)*adim(0,70,y)*(1-adim(H-220,H-20,y));if(al<=.04)continue;const alt=kis(.5+(F(x,e+7,640,30,11,4)-v)*-9),q=Math.round((al*C.telGuc+(by(x,y)-.5)*.10)*9)/9;if(q>0)t.koy(x,y,gecis(C.tel,kis(alt*.6+y/H*.5)),q)}Y('ash_curtain',t)}
{const W=1700,H=250,t=new T(W,H);for(let y=0;y<H;y++)for(let x=0;x<W;x++){const p=y/H,g=170+p*520,u=Math.abs(x-W/2-(p*40))/g,i=(1-adim(.1,1,u))*(1-adim(.35,1,p))*C.ovaIsik,q=Math.round((i+(by(x,y)-.5)*.05)*24)/24;if(q>0)t.koy(x,y,C.ovaRenk,q)}Y('plain_light',t)}
{// ön ot: ekranın altında, arkadan ışıklı koyu demetler; ayağı kapatmasın diye alçak ve seyrek
 const W=3840,H=90,t=new T(W,H),r=rng(6);for(let k=0;k<26;k++){const X=r(W),n=8+r(20)|0;for(let i=0;i<n;i++){const x0=X+(r()-.5)*150,L=r(26,82),e=r(.15,.6)*L;for(let j=0;j<L;j++){const u=j/L,x=x0+e*u*u;for(let q=0;q<(u<.5?3:u<.8?2:1);q++)t.koy(mod(x+q|0,W),H-1-j,ton(C.onOt,u*1.05-(q?.18:0),x|0,j))}}}Y('grass_front',t)}
console.log('gök',no);
