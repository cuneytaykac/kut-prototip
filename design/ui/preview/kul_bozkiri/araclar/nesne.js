// Bozkırın nesneleri: demirci ocağı, örs, çadır iskeleti, balbal, kurgan. Ton dizinli çizilir, sahnede renklenir.
const X=require('./renk.js');const{hash,noise,fbm,rng,kis,sm,K,kt,isikKenar,boru,dalga}=X;
const nl=(nx,ny,nz,L)=>nx*L[0]+ny*L[1]+nz*L[2];
// demirci ocağı: geniş kubbe gövde, basık baca, isli kemer ağız, içinde kül yığılı ateş yeri, yanda taş tezgâh
function ocak(w,s,L,{yan=1,yik=.3,h=w*1.02}={}){const o=new K(w*1.5|0,h*1.06|0),cx=o.w/2-yan*w*.12,by=o.h-1,r=rng(s);const omz=h*.6,bw=w*.17,bx=cx+yan*w*.05;
 const en=y=>{const v=(by-y);if(v<omz){const q=v/omz;return w/2*(1-.06*q-.5*Math.pow(q,2.6))}return 0};
 const bacaU=x=>h*(.99-yik*.22*(.35+.65*((x-bx)/bw*yan*.5+.5))-.05*(noise(x/(w*.045),2,s)>.5?1:0)-.03*noise(x/(w*.02),1,s));
 const kx=cx-yan*w*.03,kw=w*.185,kh=h*.36,ky=by-h*.09; // ağız
 for(let y=0;y<=by;y++){const v=by-y;for(let x=0;x<o.w;x++){let val=null,u=0;const hw=en(y);const wob=(noise(x/(w*.09),y/(w*.09),s)-.5)*w*.02;
   if(hw&&Math.abs(x-cx)<hw+wob){u=(x-cx)/hw;const nx=u*.95,ny=-.18-.75*Math.pow(v/omz,3),nz=Math.sqrt(Math.max(.05,1-nx*nx));val=.4+.46*nl(nx,ny,nz,L)}
   const bh=bw*(1+.16*Math.pow(1-kis((v-omz*.8)/(h*.2)),2));if(v>omz*.72&&v<bacaU(x)&&Math.abs(x-bx)<bh+wob*.6){u=(x-bx)/bh;const nx=u*.95,nz=Math.sqrt(Math.max(.05,1-nx*nx));const b=.4+.46*nl(nx,-.05,nz,L);if(val===null||v>omz*.9)val=b;if(v>bacaU(x)-h*.05)val+=.1;
     const is=kis((v-h*.72)/(h*.3));val-=is*.26*(.5+noise(x/(w*.05),y/(w*.12),s+3))}
   // kil kuşaklar
   for(const[kk,kl]of[[.31,.022],[.6,.026]]){const d=(v-h*kk-(noise(x/(w*.2),1,s)-.5)*h*.02)/(h*kl);if(val!==null&&Math.abs(d)<1&&v<omz+h*.05)val+=d>0?.16:-.15}
   if(val!==null&&v<omz*1.05){ // dökülen sıva altında taş, yalnız iki yerde
     const yama=fbm(x/(w*.2),y/(w*.17),s+21,2)-.5+(Math.abs(u)>.55?.07:-.02);if(yama>.09){const[c,d]=X.orgu(x+wob*3,y,w*.115,w*.07,s,.6);val+=-.1+(c-.5)*.3;if(d<.09)val-=.2}else if(yama>.075)val+=.12}
   // tezgâh
   const tx=(x-cx)*yan;if(tx>w*.3&&tx<w*.66&&v<h*.2&&tx<w*.66-(noise(3,y/9,s))*w*.03){const ust=v>h*.155;val=ust?.74:.42+(X.orgu(x,y,w*.12,w*.065,s+4,.5)[0]-.5)*.3;if(ust&&v<h*.165)val=.3;val+=-L[0]*yan*(-.12)*(tx/w)}
   if(val===null)continue;
   // ağız
   const ax=(x-kx)/kw,ay=(ky-y)/kh;let e=9;if(ay>-.1){const q=ay<.45?Math.abs(ax):Math.hypot(ax,(ay-.45)/.55);e=q}
   if(ay>0&&e<1.5){if(e<1){const kul=.2+.24*Math.pow(1-Math.abs(ax-.1*yan),1.2)+(noise(x/(w*.035),4,s)-.5)*.09;if(ay<kul){val=ay>kul-.05?.62:.4-(kul-ay)*.5;if(noise(x/(w*.022),y/(w*.018),s+8)>.72)val=.02}else{o.koy(x,y,16);if(e>.8&&ax*L[0]<0&&ay<.8)kt(o,x,y,.14);continue}}
     else{const an=Math.atan2(Math.max(0,(ay-.45)/.55),ax)*2.9;const g=an-Math.floor(an);val=ay<.45?.5+.12*nl(ax,0,.7,L)-(Math.floor(ay*6)%2?.05:0):.5+(hash(Math.floor(an),2,s)-.5)*.16+.1*nl(ax,-.6,.5,L);if(e<1.07)val-=.22;else if(e>1.42)val-=.16;else if(g<.07&&ay>=.45)val-=.2;else if(e<1.14)val+=.13}}
   else if(ay>0&&ay<2.1&&Math.abs(ax)<1.5){const is=kis(1-Math.abs(ax)/(1.05+.25*ay))*kis(2.1-ay)*(.6+.5*noise(x/(w*.05),y/(w*.16),s+5));val-=is*.62}
   else if(v<h*.09){val=.36+.1*nl(u,0,.6,L);if(v>h*.075)val+=.2}
   kt(o,x,y,val,7,.35)}}
 // körük ağzı
 const by2=by-h*.2;boru(o,cx-yan*w*.4,by2,cx-yan*w*.6,by2+h*.045,w*.032,w*.026,3,9,{seed:s});for(let y=0;y<by-omz;y++)for(let x=0;x<o.w;){if(!o.b[y*o.w+x]){x++;continue}let e=x;while(e<o.w&&o.b[y*o.w+e])e++;if(e-x<Math.max(3,w*.03))for(let k=x;k<e;k++)o.b[y*o.w+k]=0;x=e}return o}
function ors(h,L){const o=new K(h*1.7|0,h|0),c=o.w*.46;for(let y=0;y<h;y++)for(let x=0;x<o.w;x++){const v=y/h,u=(x-c)/h;let t=null;if(v>.52){const hw=.24+.05*Math.abs(v-.75)*2;if(Math.abs(u)<hw){t=.4+.4*nl(u/hw*.9,0,.5,L);if(noise(x/2.6,y/14,3)>.7)t-=.14;if(v<.56)t+=.22}}else if(v>.42){if(Math.abs(u)<.2+(v-.42)*.6)t=.3}else if(v>.26){if(Math.abs(u)<.13)t=.26+.2*nl(u*5,0,.5,L)}else{const q=v/.26;if(u>-.34&&u<.36&&q>.02)t=.42-q*.25;if(u<=-.34&&u>-.76&&q<.72*(1-(-.34-u)/.44)+.1)t=.42-q*.3;if(t!==null&&q<.2)t=.8}if(t!==null)kt(o,x,y,t,6,.3)}return o}
// çadır iskeleti
function cadir(R,s,L,{eksik=.25,kece=.35,eg=0}={}){const hw=R*.5,hr=R*.5,W=R*2.5|0,H=hw+hr+R*.2|0,o=new K(W,H),cx=W/2,by=H-1,r=rng(s),kal=Math.max(1.2,R/52);const P=(th,y)=>[cx+Math.sin(th)*R*(1+.03*Math.sin(y/hw*3.1)),by-y+Math.cos(th)*R*.06];const T=th=>[cx+eg*R+Math.sin(th)*R*.16,by-hw-hr+R*.045*Math.cos(th)+Math.sin(th)*R*.04];
 const yuz=on=>{const lo=on>0?1:4,hi=on>0?9:9;for(let k=0;k<17;k++){const a=k/16*3.14159-1.5708;for(const yo of[-1,1]){if(hash(k,yo+2,s+on)<eksik*(on>0?1:.7))continue;const t0=r()<.18?r(.35,.7):1;let p=null;for(let q=0;q<=6;q++){const th=a+yo*q/6*.46;if(q/6>t0||Math.abs(th)>1.57)break;const c=P(on<0?Math.PI-th:th,q/6*hw);if(p)boru(o,...p,...c,kal*.72,kal*.72,lo,hi,{seed:k});p=c}}}
  for(let k=0;k<11;k++){const th=k/10*3-1.5;if(hash(k,9,s+on)<eksik*1.15)continue;const a=P(on<0?Math.PI-th:th,hw),b=T(on<0?Math.PI-th:th),m=[a[0]*.45+b[0]*.55,a[1]*.36+b[1]*.64-R*.03];boru(o,...a,...m,kal,kal,lo,hi,{seed:k});if(hash(k,11,s)>.24)boru(o,...m,...b,kal,kal*.85,lo,hi,{seed:k})}
  let p=null;for(let k=0;k<=20;k++){const th=k/20*3.14-1.57,c=P(on<0?Math.PI-th:th,hw);if(p)boru(o,...p,...c,kal*1.25,kal*1.25,lo,hi,{seed:3});p=c}};
 yuz(-1);
 for(let x=0;x<W;x++)for(let y=0;y<H;y++){const u=(x-cx)/R,yy=by-y;if(Math.abs(u)>1.02||yy<0)continue;const cat=hw+hr*(1-Math.pow(Math.max(0,Math.abs(u-eg*kis((yy-hw)/hr))-.16)/.86,1.25));if(yy>cat)continue;const m=fbm(x/(R*.42),y/(R*.6),s+8,2)+(L[0]*u>0?-.02:.05)+(yy>hw?.02:-.03);const e=m-(1-kece-.1);if(e<0)continue;let v=.42+.4*nl(u*.95,yy>hw?-.6:-.05,.5,L)+.16*Math.sin(u*17+yy/(R*.5)+s)*.5;if(Math.abs(yy-hw)<R*.022)v-=.16;if(e<.02)v+=.12;kt(o,x,y,v,6,.4)}
 yuz(1);let p=null;for(let k=0;k<=24;k++){const c=T(k/24*6.283);if(p)boru(o,...p,...c,kal*1.7,kal*1.7,1,10,{seed:5});p=c}return o}
// balbal: aşınmış, sade; kaş-burun, ellerde kap
function balbal(h,s,L,t={}){const w=h*(t.en||.46)|0,o=new K(w+8,h+4),B=t.bas||.31,kf=t.kafa||.58,om=t.omuz||.86,g=(d,q)=>Math.exp(-d*d/(q*q));const en=v=>{let a=0;if(v<B*1.02){const q=(v-B/2)/(B/2);a=kf*Math.sqrt(Math.max(0,1-Math.abs(q)**2.6))}if(v>B*.88){const q=kis((v-B*.88)/.1);a=Math.max(a,q<1?kf*.74+(om-kf*.74)*Math.sqrt(q):om-(v-B-.02)*.2)}return a};
 const Z=(x,y)=>{const u=x/w*2-1,v=y/h,e=(noise(y/(h*.09),1,s)-.5)*.08;if(t.kirik&&v<B*.5+(u*.5+(noise(x/(w*.12),3,s)-.5)*.25)*B)return-1;const hw=en(v),a=Math.abs(u+e)/hw;if(hw<=0||a>=1)return-1;let z=Math.sqrt(1-a*a)*.46;const fy=v/B,fx=u/kf;if(fy<1.02){z+=.16*g(fy-(.36+Math.abs(fx)*(t.kas||0)),.08)*g(fx,.7)+.2*g(fx,.17)*kis((fy-.36)*7)*kis((.74-fy)*14)-.1*g(Math.abs(fx)-.4,.2)*g(fy-.52,.09)-.06*g(fy-.86,.04)*g(fx,.3)}else{const q=(v-B)/(1-B),au=Math.abs(u);z+=.13*g(au-(.92-q*1.35)*om,.12)*kis((.55-q)*9)+.15*g(q-.46,.075)*g(u,.17)-.05*g(q-.68,.018)+.03*g(q-.72,.03)}return z+(fbm(x/(h*.05),y/(h*.05),s,2)-.5)*.06};
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const z=Z(x,y);if(z<0)continue;const kk=w*.5,a=Z(x-2,y),b=Z(x+2,y),c=Z(x,y-2),d=Z(x,y+2),dx=((b<0?z-.2:b)-(a<0?z-.2:a))*kk/4,dy=((d<0?z-.1:d)-(c<0?z-.2:c))*kk/4,n=1/Math.hypot(dx,dy,1);kt(o,x+2,y+2,.38+.5*nl(-dx*n,-dy*n,n,L)-(y/h)*.1,6,.35)}
 return t.eg?egik(o,t.eg):o}
function egik(o,a){const c=Math.cos(a),s=Math.sin(a),W=Math.ceil(o.w*Math.abs(c)+o.h*Math.abs(s))+2,H=Math.ceil(o.h*Math.abs(c)+o.w*Math.abs(s))+2,n=new K(W,H);for(let y=0;y<H;y++)for(let x=0;x<W;x++){const dx=x-W/2,dy=y-H/2,v=o.al(Math.round(dx*c+dy*s+o.w/2),Math.round(-dx*s+dy*c+o.h/2));if(v)n.b[y*W+x]=v}return n}
module.exports={ocak,ors,cadir,balbal,egik};
