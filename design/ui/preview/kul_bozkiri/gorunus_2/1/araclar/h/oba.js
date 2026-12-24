// Yıkık obanın nesneleri: çökmüş çadır, kağnı, demirci ocağı, örs, kazan, çit, teker, balbal, direk. Üç boyutlu kurulur.
// Ölçü: k=1 iken 86 piksel = 1 metre (çırak 147 px).
const Q=require('./hacim.js');const{noise,fbm,hash,rng,kis,sm,ara,top,kat,cik,nrm,capraz,Hacim,boya,MZ:M}=Q;const PI=Math.PI;
const bump=(t,c,w)=>{let d=Math.abs(((t-c+PI*3)%(PI*2))-PI)/w;return d>=1?0:(1-d*d)**2};
const damar=s=>(t,q)=>(noise(t/26,q*2.6+s*5,s)-.5)*.75+(noise(t/9,q*5,s+3)>.8?-.28:0);
// ---- çadırın çatı halkası (tündük): çember ve çapraz çubuklar
function halka(H,o,ex,ey,r,k,s=1){const ez=capraz(ex,ey),P=(a,q=1,z=0)=>top(o,top(top(kat(ex,Math.cos(a)*r*q),kat(ey,Math.sin(a)*r*q)),kat(ez,z)));let p=null;for(let i=0;i<=30;i++){const c=P(i/30*PI*2);if(p)H.boru(p,c,4.6*k,4.6*k,M.AHSAP,{s});p=c}
 for(let i=0;i<30;i+=2){const a=i/30*PI*2;H.boru(P(a,.99),P(a,1.17),2.2*k,1.8*k,M.AHSAP)}
 for(const[a,b]of[[.25,0],[.25,.16],[.25,-.16],[1.82,0],[1.82,.16],[1.82,-.16]]){const n=9;let q=null;for(let i=0;i<=n;i++){const t=i/n*2-1,x=t*Math.sqrt(1-b*b),c=top(P(a,x),top(kat(top(kat(ex,-Math.sin(a)),kat(ey,Math.cos(a))),b*r),kat(ez,(1-t*t)*r*.2)));if(q)H.boru(q,c,2.6*k,2.6*k,M.AHSAP);q=c}}}
// ---- çadır. tur 'yatik': yana yatmış, keçesi yırtık; 'iskelet': çatısı düz çökmüş, basılabilir üst
function cadir(k=1,{tur='yatik',s=3,yon=1,kece=.62,halkaYer=[.62,.95],duvarB=132,egim=.1}={}){const R=212*k,hw=duvarB*k,cr=46*k,r=rng(s),isk=tur=='iskelet';const H=new Hacim(R*3.3,R*1.72,R*1.6,R*1.72-22*k,egim);
 const tc=.95*yon,c=t=>isk?0:bump(t,tc,1.25);// çöken yan
 const AX=isk?0:yon*R*.30,AY=isk?hw*1.12:hw+58*k,AZ=0,yat=isk?0:yon*.2;
 const duv=(t,v,e=0)=>{const q=c(t),h=hw*(isk?1.16:1)*(1-.80*q)*(isk?1:1+.16*Math.sin(t-1.2*yon)*-yon),rr=(R+e)*(1+.20*q*(1-v*.4))+(isk?0:Math.sin(v*PI)*5*k);const y=v*h;return[Math.sin(t)*rr+yat*y*2.2,y,Math.cos(t)*rr*.86]};
 const cat=(t,v,e=0)=>{const a=duv(t,1,e),b=[AX+Math.sin(t)*cr*1.1,AY+(isk?0:Math.cos(t+.8)*12*k),AZ+Math.cos(t)*cr],p=ara(a,b,v),sg=Math.sin(v*PI);p[1]+=(isk?9*k*sg:26*k*sg*(1-1.5*c(t)))+e*.8-(isk?0:c(t)*sg*20*k);return p};
 // kafes duvar
 const N=isk?25:23,yok=(i,yo)=>{const t=i/N*PI*2-PI;return isk?hash(i,yo+5,s)<(Math.abs(t)<PI/2?.14:.05):hash(i,yo+5,s)<.08+.42*c(t)};
 for(let i=0;i<N;i++)for(const yo of[-1,1]){if(yok(i,yo))continue;const t0=i/N*PI*2-PI,kr=hash(i,yo+9,s)<.16+.4*c(t0)?r(.35,.8):1;let p=null;for(let q=0;q<=6;q++){const v=q/6;if(v>kr)break;const cc=duv(t0+yo*v*.62,v*1.02,yo*1.6*k);if(p)H.boru(p,cc,2.7*k,2.7*k,M.AHSAP,{s:i,kirik:kr<1&&(q+1)/6>kr?7*k:0});p=cc}}
 // kapı söveleri
 for(const t of isk?[-.62,-.30]:[-.78*yon]){const a=duv(t,0,3*k),b=duv(t,1.04,3*k);H.boru(a,b,5*k,5*k,M.AHSAP,{s:7,doku:damar(4)})}
 // üst kuşak halatı ve alt halat
 for(const[v,w,m]of[[1.0,3.6,M.AHSAP],[.62,1.7,M.IP]]){let p=null;for(let i=0;i<=64;i++){const t=i/64*PI*2-PI,q=duv(t,v,4*k);if(p&&!(m==M.IP&&hash(i>>3,3,s)<.3))H.boru(p,q,w*k,w*k,m);p=q}}
 // çatı sırıkları
 const S=isk?22:27;for(let i=0;i<S;i++){const t=i/S*PI*2-PI,q=c(t);if(hash(i,20,s)<(isk?.1:.14+.5*q))continue;const kr=hash(i,21,s)<(isk?.12:.22+.3*q),v1=kr?r(.45,.8):1.06;let p=null;for(let j=0;j<=5;j++){const v=j/5*v1,z=cat(t,v,-1);if(kr)z[1]+=v*v*14*k*(hash(i,22,s)-.2);if(p)H.boru(p,z,3.1*k,2.7*k,M.AHSAP,{s:i,kirik:kr&&j==5?16*k:0});p=z}}
 // devrik sırıklar: yıkıntıdan dışarı fırlar
 if(!isk)for(let i=0;i<7;i++){const a=[AX+r(-60,70)*k,r(28,60)*k,r(-30,70)*k],u=yon*r(.1,.95);H.boru(a,[a[0]+Math.sin(u)*r(90,150)*k,a[1]+Math.cos(u)*r(70,135)*k,a[2]+r(-20,40)*k],3.1*k,2.6*k,M.AHSAP,{s:i+40,kirik:12*k})}
 else for(let i=0;i<15;i++){if(i>8){const x=[-.72,-.5,-.33,.36,.55,.8][i-9]*R,u=[-.35,-.1,.5,-.42,.15,.5][i-9],h=[66,104,58,84,112,50][i-9]*k;H.boru([x,hw*1.1,-R*.5],[x+Math.sin(u)*h,hw*1.16+Math.cos(u)*h,-R*.55],3.6*k,2.8*k,M.AHSAP,{s:i+40,kirik:12*k});continue}const x=r(-.95,.75)*R,z=r(-.2,.55)*R,L=r(120,240)*k,e=r(-.09,.09);H.boru([x,hw*1.16+r(6,17)*k,z],[x+L*Math.cos(e),hw*1.16+r(6,18)*k,z+r(-30,40)*k],3.4*k,2.8*k,M.AHSAP,{s:i+40,kirik:10*k,doku:damar(i)})}
 // keçe örtü: kıvrımlı, yırtık kenarlı; üst kuşağında solmuş koç boynuzu sırası
 const dik=(t,v)=>Math.sin(t*19+Math.sin(v*4+t*3)*1.2)*.5+Math.sin(t*41+v*5)*.22;
 const yir=(u,v,f)=>fbm(u*2.3+f,v*1.9+f*3,s,3)+(noise(u*21,v*9,s+4)-.5)*.09;
 const mot=(t,v)=>{const w=v;if(w>.86||w<.58)return 0;if(w>.825||w<.615)return 1;const u=((t*7)%1+1)%1-.5,y=(w-.72)/.105,a=Math.abs(u)*2.1;return Math.abs(Math.hypot(a-.52,y*.62)-.34)<.13&&!(a>.52&&y<-.05)||a<.12&&y<.55?1:0};
 const kd=isk?[-1.55,1.55]:[-2.9,2.9];
 H.yuzey((u,v)=>{const p=duv(u,v,(8+dik(u,v)*5)*k);if(isk)p[1]-=v>.9?2*k:0;return p},isk?70:120,12,M.KECE,{u0:kd[0],u1:kd[1],sil:(u,v)=>{const q=yir(u,v,1);if(isk)return v<.62+.5*(q-.5)*3||q>.60;return q>kece+.02-.34*c(u)-(v<.18?.06:0)-(Math.abs(u+.78*yon-.0)<.15&&v<.86?1:0)},al:(u,v)=>{const a=(fbm(u*3,v*4,s+8,2)-.5)*.5+dik(u,v)*.12-(v<.12?.25:0);return mot(u,v)?[a,M.SUS]:a}});
 if(!isk)H.yuzey((u,v)=>cat(u,v,(9+dik(u,v*.5)*6*(1-v*.5))*k),110,16,M.KECE,{u0:-PI,u1:PI,v0:-.04,v1:.98,sil:(u,v)=>{const q=yir(u*.8,v*1.4,5);return q>kece-.10*0-.42*c(u)-.30*Math.max(0,v-.62)*2.2+.04},al:(u,v)=>(fbm(u*2.6,v*5,s+9,2)-.5)*.5+dik(u,v)*.14-(Math.abs(v-.5)<.018?.3:0)});
 else{// düz çökmüş çatı keçesi: üst kenar okunaklı
  H.yuzey((u,v)=>{const x=(u*2-1)*R*1.03,z=(v*2-1)*R*.8,e=Math.sqrt(Math.max(0,1-(x/R/1.03)**2));return[x,hw*1.16+20*k-Math.max(0,Math.abs(u*2-1)-.9)*60*k+(noise(u*9,v*5,s)-.5)*7*k,z*e+6*k]},60,14,M.KECE,{sil:(u,v)=>yir(u*3,v*1.6,3)>.63&&v<.93,al:(u,v)=>(fbm(u*9,v*5,4,2)-.5)*.5});
  // önden sarkan yırtık etek
  H.yuzey((u,v)=>{const a=(u*2-1)*1.5,p=duv(a,1,9*k);return[p[0]*1.02,hw*1.16+19*k-v*(62+44*noise(u*7,2,s))*k-Math.max(0,Math.abs(u*2-1)-.9)*60*k,p[2]+Math.sin(u*46+v*2)*5*k*(.3+v)+4*k]},90,12,M.KECE,{sil:(u,v)=>v>.30+.72*noise(u*15,3,s+2)+(noise(u*60,v*6,s)-.5)*.16||yir(u*5,v,7)>.67,al:(u,v)=>(v<.10?.25:0)-(v>.13&&v<.17?.35:0)+Math.sin(u*46+v*2)*.16+(noise(u*20,v*5,5)-.5)*.3})}
 // rüzgârda savrulan parçalar
 const ucus=isk?[[-R*.98,hw*1.2+14*k,30*k,-1,70,26],[R*.92,hw*1.18+10*k,R*.35,1,96,34]]:[[AX+14*k,AY+22*k,20*k,1,150,46],[AX-34*k,AY+4*k,60*k,1,96,30],[-yon*R*.62,hw*1.0,R*.55,1,70,26]];
 ucus.forEach(([x,y,z,yo,L,g],n)=>H.yuzey((u,v)=>[x+Math.abs(yo)*u*L*k*(1-.1*v),y-v*g*k*(1-.35*u)+Math.sin(u*5.6+n*1.7+v*.8)*13*k*(.25+u)+u*u*(n?-14:16)*k,z+Math.cos(u*5.2+n)*16*k*u],26,6,M.KECE,{sil:(u,v)=>u>.62+.42*noise(v*4.5,n,s+6)||yir(u*3,v*2,n+11)>.68||v>.9-.35*noise(u*7,n,s),al:(u,v)=>Math.sin(u*5.6+n*1.7+v)*.22+(v<.12?.2:0)}));
 // yerdeki çatı halkası
 {const[a,b]=isk?[-1.18,.98]:halkaYer,o=isk?[R*.40,24*k,R*1.12]:[-yon*R*a,30*k,R*b],e=isk?.5:.62,q=yon*(isk?-.2:.22);halka(H,o,nrm([Math.cos(q),Math.sin(q),.1]),nrm([-Math.sin(q),Math.cos(q)*Math.sin(e),-Math.cos(e)]),47*k,k,s)}
 return H}
// ---- kağnı tekeri: üç kalın tahta, iki kuşak, göbek
function teker(H,o,ex,ey,r,k,{s=1,kopuk=0,dolu=1}={}){const ez=nrm(capraz(ex,ey)),th=8*k;const yir=(x,y)=>kopuk&&x*.6-y>.62+.12*(noise(x*7,y*9,s)-.5)*2;const f=z=>H.levha(top(o,kat(ez,z)),kat(ex,r),kat(ey,r),M.AHSAP,{sil:(u,v)=>{const q=Math.hypot(u,v);return q>1||yir(u,v)},al:(u,v)=>{const q=Math.hypot(u,v),t=Math.abs(u)<.3?0:u<0?1:2;let a=(noise(u*9+t*7,v*2.4,s)-.5)*.55+(t-1)*.05;if(Math.abs(Math.abs(u)-.30)<.022)a-=.6;if(q>.9)a+=.12;else if(q>.875)a-=.35;if(noise(u*22+3,v*4,s+2)>.83)a-=.25;return a}});f(th);f(-th);
 let p=null;for(let i=0;i<=40;i++){const a=i/40*PI*2,c=[Math.cos(a),Math.sin(a)];const q=top(o,top(kat(ex,c[0]*r),kat(ey,c[1]*r)));if(p&&!yir(c[0]*.98,c[1]*.98)){const b=p;H._uc(H.don(top(b,kat(ez,th))),H.don(top(q,kat(ez,th))),H.don(top(q,kat(ez,-th))),M.AHSAP,{al:()=>-.1});H._uc(H.don(top(b,kat(ez,th))),H.don(top(q,kat(ez,-th))),H.don(top(b,kat(ez,-th))),M.AHSAP,{al:()=>-.1})}p=q}
 for(const y of[-.44,.44]){const L=Math.sqrt(1-y*y)*.93;H.kutu(top(top(o,kat(ey,y*r)),kat(ez,th+3*k)),kat(ex,L*r*(kopuk&&y<0?.6:1)),kat(ey,.075*r),kat(ez,3.4*k),M.AHSAP,{al:(u,v)=>(noise(u*7,v*2+y*9,s)-.5)*.5+.05})}
 H.boru(top(o,kat(ez,-th)),top(o,kat(ez,th+13*k)),.17*r,.14*r,M.AHSAP,{s});H.levha(top(o,kat(ez,th+13*k)),kat(ex,.15*r),kat(ey,.15*r),M.AHSAP,{sil:(u,v)=>Math.hypot(u,v)>1,al:(u,v)=>Math.hypot(u,v)<.45?-.7:.15})}
function kagni(k=1){const H=new Hacim(560*k,330*k,250*k,310*k,.13);const e=-.085,rx=.20,A=(x,y,z)=>{const c=Math.cos(e),s=Math.sin(e),y1=y*Math.cos(rx)-z*Math.sin(rx),z1=y*Math.sin(rx)+z*Math.cos(rx);return[x*c-y1*s,x*s+y1*c+88*k,z1]};const B=(x,y,z,X,Y,Z,a,b,o)=>H.boru(A(x*k,y*k,z*k),A(X*k,Y*k,Z*k),a*k,b*k,M.AHSAP,o);
 // arka teker yerinde
 teker(H,A(18*k,-20*k,-74*k),A(1,0,0).map((v,i)=>v-A(0,0,0)[i]),A(0,1,0).map((v,i)=>v-A(0,0,0)[i]),62*k,k,{s:3});B(18,-20,-96,18,-20,86,8,7,{s:4,kirik:8*k});
 // yan kirişler öne doğru birleşir, ok havaya kalkar
 for(const z of[-50,50]){B(-150,0,z,120,0,z*.92,8.5,8,{s:z+60,doku:damar(3)});B(118,0,z*.92,212,13,z*.24,8,6.5,{s:5,doku:damar(5)})}B(196,11,0,306,48,2,7,5,{s:6,doku:damar(6),kirik:12*k});
 for(const x of[-140,-60,30,112])B(x,-7,-54,x,-7,54,5,5,{s:x+200});
 // döşeme tahtaları: biri kırık, biri eksik
 for(let i=0;i<7;i++){if(i==4)continue;const z=-45+i*15,x1=i==2?38:i==5?84:116,o=A((-148+x1)/2*k,8*k,z*k),q=A(0,0,0),d=(a,b,c)=>A(a*k,b*k,c*k).map((v,n)=>v-q[n]);H.kutu(o,d((x1+148)/2,0,0),d(0,3.4,0),d(0,0,6.6),M.AHSAP,{sil:i==2||i==5?(u,v)=>u>1-.14*noise(v*4,i,3)*1.5&&false:null,al:(u,v)=>(noise(u*13+i*5,v*2,i)-.5)*.6+(i%3-1)*.09+.04})}
 // dikmeler ve kopuk küpeşte
 for(const z of[-52,52])for(const[x,h]of z>0?[[-132,46],[-72,30],[92,44]]:[[-132,46],[-72,47],[-6,45],[52,47],[98,46]])B(x,2,z,x-3,h,z*1.12,4.2,3.6,{s:x+z+300,kirik:h==30?9*k:0});B(-140,44,-58,104,45,-58,4,3.6,{s:9});B(-138,43,58,-84,44,58,4,3.6,{s:10,kirik:10*k});
 // öne devrilmiş, arabaya yaslanmış teker
 teker(H,[-62*k,58*k,104*k],nrm([.98,-.16,-.12]),nrm([.12,.93,-.34]),62*k,k,{s:8,kopuk:1});
 return H}
// ---- demirci ocağı: taş tabla, köşe direkleri, geniş açık ağız, isli davlumbaz; yanında deri körük
function ocak(k=1,{s=3}={}){const H=new Hacim(620*k,390*k,330*k,372*k,.12),r=rng(s);
 const tas=(x0,x1,y0,y1,z0,z1,sx,sy,sd,is=0)=>{// taş örgülü blok: ön ve yan yüz kabartmalı
  H.kabart((x,y)=>{if(x<x0*k||x>x1*k)return null;const X=x/k,Y=y/k;if(Y<y0||Y>y1)return null;const[t,d]=Q.orgu(X+(noise(X/14,Y/11,sd)-.5)*7,Y+(noise(X/18,Y/12,sd+3)-.5)*6,sx,sy,sd,.62);const der=d<.10?(.10-d)*60:0,kb=Math.min(d,.32)*13;const ky=Math.max(0,3-Math.min(X-x0,x1-X))*1.2+Math.max(0,3-(y1-Y))*1.2;return[(z1+kb-der-ky)*k,is&&noise(X/16,Y/20,sd+7)>is?M.IS:M.TAS,(t-.52)*1.0-(d<.09?.45:0)]},x0*k,y0*k,x1*k,y1*k);
  H.levha([(x0+x1)/2*k,y1*k,(z0+z1)/2*k],[(x1-x0)/2*k,0,0],[0,0,(z1-z0)/2*k],M.TAS,{al:(u,v)=>(noise(u*(x1-x0)/22,v*3,sd)-.5)*.7})};
 // arka duvar (içi isli)
 H.levha([12*k,130*k,-62*k],[118*k,0,0],[0,62*k,0],M.IS,{al:(u,v)=>{const[t,d]=Q.orgu(u*118,v*62,34,17,s,.6);return(t-.5)*.6-(d<.08?.3:0)+Math.max(0,-v-.35)*.35}});
 tas(-120,144,0,74,-70,52,60,29,s);for(const[x,z,a,b,q]of[[-122,40,24,20,31],[-84,58,20,14,32],[146,44,26,24,33],[108,60,19,13,34],[176,56,15,11,35],[-20,62,17,10,36],[34,60,22,12,37]])tasTop(H,[x*k,b*.55*k,z*k],a*k,b*k,a*.7*k,q);// tabla
 tas(-126,150,70,84,-74,60,64,16,s+2);// tabla ağzı, çıkıntılı kapak taşı
 // köşe direkleri
 tas(-112,-70,84,166,10,46,34,21,s+4,.62);tas(98,136,84,166,10,46,34,21,s+5,.62);
 for(const z of[-60])for(const x of[-104,118])H.boru([x*k,80*k,z*k],[x*k,170*k,z*k],16*k,15*k,M.IS);
 // davlumbaz ve baca: taş ve kerpiç örgü, sıvası yama yama kalmış, ağızdan yukarı isli, bir köşesi çökmüş
 const bh=178,cx=v=>12+14*v*v,ga=v=>60+80*Math.pow(1-v,1.9),de=v=>30+38*Math.pow(1-v,2);
 const hd=(t,v,e=0)=>{const c=Math.sin(t),z=Math.cos(t),q=Math.pow(Math.abs(c)**4+Math.abs(z)**4,-1/4),yu=1+(noise(t*2+5,v*5,s)-.5)*.07;return[(cx(v)+c*q*(ga(v)*yu+e))*k,(168+v*bh)*k,(-8+z*q*(de(v)*yu+e))*k]};
 const X_=(t,v)=>[t*ga(v)*.8+300,v*bh];
 const tepe=t=>.93-.44*bump(t,-1.15,1.25)-.16*bump(t,.75,.8)+(noise(t*2.6+4,1,s)-.5)*.10+(Math.floor(noise(t*7,3,s)*4)/4-.4)*.07+(noise(t*15,3,s)-.5)*.03;// yana doğru yıkılmış
 H.yuzey((t,v)=>hd(t,v,-9),70,30,M.IS,{u0:-PI,u1:PI,sil:(t,v)=>v>tepe(t)-.05});
 const or=(t,v)=>{const[X,Y]=X_(t,v);return Q.orgu(X+(noise(X/13,Y/9,s)-.5)*6,Y,37,17,s+9,.5)},siv=(t,v)=>{const[X,Y]=X_(t,v);return fbm(X/44+7,Y/40,s+31,3)};
 H.yuzey((t,v)=>{const[,q]=or(t,v),y=siv(t,v)<.43;return hd(t,v,y?2.5:q<.10?-4:Math.min(q,.3)*9-2)},190,84,M.TAS,{u0:-PI,u1:PI,sil:(t,v)=>v>tepe(t),al:(t,v)=>{const[X,Y]=X_(t,v),y=siv(t,v)<.43,[c,q]=or(t,v);const is=1.05-Math.hypot(t*.62+.04,v*1.15)*.95+(noise(X/19,Y/34,s+8)-.5)*.34;let m=y?M.KIL:M.TAS,a=y?(fbm(X/22,Y/16,s+6,2)-.5)*.45-.05:(c-.5)*.8-(q<.09?.5:0);if(is>.40){m=M.IS;a=a*.8+(is<.52?.16:0)}else if(is>.28)a-=.22;return[a-.05,m]}});
 // ağzın üstünde üç iri isli taş
 for(const[x,y,a,b,q]of[[-84,164,46,17,41],[6,168,58,18,42],[102,163,50,18,43]])tasTop(H,[x*k,y*k,44*k],a*k,b*k,22*k,q,q==42?M.IS:M.TAS);
 // içeride: kül yığını, kömür, sönmüş odun
 H.kabart((x,y)=>{const X=x/k-8,h=84+30*Math.exp(-((X/52)**2))+(noise(X/12,3,s)-.5)*7;const Y=y/k;if(Math.abs(X)>84||Y<82||Y>h)return null;return[(20+(h-Y)*.9+(noise(X/7,Y/6,s)-.5)*5)*k,noise(X/8,Y/6,s+3)>.66?M.IS:M.KUL,(noise(X/6,Y/5,s+2)-.5)*.5]},-90*k,82*k,100*k,124*k);
 H.boru([-46*k,92*k,40*k],[30*k,112*k,34*k],6*k,5*k,M.IS,{kirik:9*k});H.boru([52*k,90*k,42*k],[-8*k,116*k,30*k],5*k,4*k,M.IS,{kirik:9*k});
 // kancada asılı maşa ve çekiç
 H.boru([139*k,150*k,56*k],[141*k,92*k,62*k],2.2*k,2.2*k,M.DEMIR);H.boru([139*k,150*k,56*k],[147*k,93*k,62*k],2.2*k,2.2*k,M.DEMIR);H.boru([128*k,152*k,64*k],[127*k,104*k,66*k],2.6*k,2.6*k,M.AHSAP);H.kutu([127*k,101*k,66*k],[10*k,0,0],[0,6*k,0],[0,0,6*k],M.DEMIR);
 // körük: iki tahta arasında kıvrımlı deri; sehpa üstünde, burnu ocağa girer
 const kx=-134,by=96,e=(t)=>8+Math.pow(t,.8)*50,U=128;const kor=(t,yo)=>[(kx-14-t*U)*k,(by+yo*e(t)*.5+t*6)*k,0];
 H.yuzey((u,v)=>{const t=u,a=(v-.5)*2,kv=Math.sin(v*PI*9),w=(16+30*Math.pow(Math.sin(Math.min(1,t*1.05)*PI*.62),.8))*k;const p=kor(t,a*.96);p[2]=w*(1+kv*.13)-2*k;p[1]+=-Math.sin(u*PI)*4*k;return p},26,72,M.DERI,{sil:(u,v)=>Math.hypot((u-.62)*2.1,(v-.42)*1.6)<.17+.09*noise(u*20,v*20,2),al:(u,v)=>Math.sin(v*PI*9)*.30+(noise(u*9,v*6,3)-.5)*.35});
 H.yuzey((u,v)=>{const p=kor(1,(v-.5)*1.92);p[0]-=Math.sin(v*PI*9)*3*k;p[2]=(u*2-1)*36*k;return p},8,72,M.DERI,{al:(u,v)=>Math.sin(v*PI*9)*.3});
 for(const yo of[-1,1]){const n=16;for(let i=0;i<n;i++){const t=i/n,t2=(i+1)/n,a=kor(t,yo*1.06),b=kor(t2,yo*1.06),w=q=>(18+32*Math.pow(Math.sin(Math.min(1,q*1.05)*PI*.62),.8))*k;const A=[a[0],a[1]+3*k,w(t)],B=[b[0],b[1]+3*k,w(t2)],C=[a[0],a[1]-3*k,w(t)],D=[b[0],b[1]-3*k,w(t2)],E=[a[0],a[1]+3*k,-w(t)],F=[b[0],b[1]+3*k,-w(t2)];const al=()=>(hash(i,yo,2)-.5)*.2;H.ucgen(A,B,C,M.AHSAP,{al});H.ucgen(B,D,C,M.AHSAP,{al});H.ucgen(A,B,E,M.AHSAP,{al});H.ucgen(B,F,E,M.AHSAP,{al})}}
 H.boru([(kx-16)*k,by*k,0],[(kx+34)*k,(by-3)*k,0],9*k,6*k,M.DEMIR);H.boru([(kx-U-10)*k,(by+36)*k,0],[(kx-U-60)*k,(by+44)*k,8*k],4.5*k,4*k,M.AHSAP,{s:4});
 // sehpa ve kaldıraç direği
 for(const[x,z]of[[-160,30],[-160,-30],[-248,34],[-248,-34]])H.boru([x*k,0,z*k],[(x+(x<-200?8:-6))*k,(x<-200?74:86)*k,z*k*.8],6*k,5*k,M.AHSAP,{s:x+z,doku:damar(2)});H.boru([-262*k,42*k,32*k],[-146*k,50*k,30*k],4.6*k,4.4*k,M.AHSAP,{s:3});
 H.boru([-214*k,0,-34*k],[-206*k,232*k,-34*k],7*k,5.5*k,M.AHSAP,{s:8,doku:damar(8)});H.boru([-290*k,190*k,-30*k],[-128*k,236*k,-30*k],5*k,4*k,M.AHSAP,{s:9,kirik:10*k});H.boru([-282*k,193*k,-28*k],[-272*k,142*k,0],1.4*k,1.4*k,M.IP);
 return H}
function ors(k=1){const H=new Hacim(170*k,120*k,80*k,108*k,.14);
 H.yuzey((u,v)=>{const t=u*PI*2,r=(31+3*Math.sin(t*3)+2.5*(1-v)+(noise(u*9,v*2,3)-.5)*3)*k;return[Math.sin(t)*r,v*47*k,Math.cos(t)*r]},44,6,M.AHSAP,{al:(u,v)=>(noise(u*46,v*2,4)-.5)*.85});H.yuzey((u,v)=>[Math.sin(u*PI*2)*33*k*v,47*k,Math.cos(u*PI*2)*33*k*v],30,3,M.KIRIK,{al:(u,v)=>Math.sin(v*26)*.2});
 for(const y of[12,37])H.yuzey((u,v)=>[Math.sin(u*PI*2)*36.5*k,(y+v*6)*k,Math.cos(u*PI*2)*36.5*k],40,1,M.DEMIR);
 const kt=(x,y,z,a,b,c,o)=>H.kutu([x*k,y*k,z*k],[a*k,0,0],[0,b*k,0],[0,0,c*k],M.DEMIR,o);kt(0,52,0,27,5,17);
 H.yuzey((u,v)=>{const t=u*PI*2,q=1-Math.sin(v*PI)*.42,cx=Math.cos(t),sx=Math.sin(t),g=Math.max(Math.abs(cx),Math.abs(sx));return[sx/g*22*q*k,(56+v*17)*k,cx/g*13*q*k]},40,8,M.DEMIR);
 kt(-3,81,0,33,8,13,{al:(u,v)=>(noise(u*6,v*3,5)-.5)*.35});kt(-3,89.5,0,33,1.2,13,{al:()=>.3});
 H.yuzey((u,v)=>{const a=u*PI*2,r=11.5*Math.pow(1-v,.62)*k;return[(30+v*46)*k,(80+v*7)*k+Math.sin(a)*r*.75,Math.cos(a)*r]},20,12,M.DEMIR);H.yuzey((u,v)=>[(-36-v*17)*k,(88-u*(13-v*9))*k,(6-v*2)*k],3,5,M.DEMIR);H.levha([-44*k,88.5*k,0],[10*k,0,0],[0,0,10*k],M.DEMIR,{al:()=>.3});
 return H}
// ---- devrik kazan, ocak halkası, çit
function kazan(k=1){const H=new Hacim(170*k,120*k,80*k,104*k,.14);const R=48;H.yer(-.92,0,.62,[0,46*k,0]);// ağzı sağ öne bakar
 H.yuzey((u,v)=>{const t=u*PI*2,a=v*PI*.56;return[Math.sin(t)*Math.sin(a)*R*k,-Math.cos(a)*R*.92*k,Math.cos(t)*Math.sin(a)*R*k]},48,16,M.DEMIR,{al:(u,v)=>(fbm(u*14,v*6,3,2)-.5)*.6-(v<.35?.12:0)});
 H.yuzey((u,v)=>{const t=u*PI*2,a=v*PI*.56;return[Math.sin(t)*Math.sin(a)*(R-4)*k,-Math.cos(a)*(R-4)*.92*k,Math.cos(t)*Math.sin(a)*(R-4)*k]},48,14,M.IS);
 let p=null;for(let i=0;i<=40;i++){const t=i/40*PI*2,q=[Math.sin(t)*R*.99*k,9*k,Math.cos(t)*R*.99*k];if(p)H.boru(p,q,4.2*k,4.2*k,M.DEMIR);p=q}
 for(const t of[0,PI*.5,PI,PI*1.5]){const o=[Math.sin(t)*(R+2)*k,2*k,Math.cos(t)*(R+2)*k];let a=null;for(let i=0;i<=8;i++){const u=i/8*PI,b=[o[0]+Math.sin(t)*Math.sin(u)*11*k+Math.cos(t)*Math.cos(u)*10*k,o[1]-3*k,o[2]+Math.cos(t)*Math.sin(u)*11*k-Math.sin(t)*Math.cos(u)*10*k];if(a)H.boru(a,b,2.4*k,2.4*k,M.DEMIR);a=b}}
 for(let i=0;i<3;i++){const t=i*2.09+.5;H.boru([Math.sin(t)*22*k,-38*k,Math.cos(t)*22*k],[Math.sin(t)*29*k,-60*k,Math.cos(t)*29*k],4.5*k,3*k,M.DEMIR)}H.D=null;return H}
function tasTop(H,o,a,b,c,s,m=M.TAS){const r=rng(s),P=[];for(let i=0;i<9;i++){const t=r(PI*2),f=Math.acos(r(-1,1));P.push([Math.sin(f)*Math.cos(t),Math.cos(f),Math.sin(f)*Math.sin(t),r(.70,.93)])}
 H.yuzey((u,v)=>{const t=u*PI*2,f=v*PI,d=[Math.sin(f)*Math.cos(t),Math.cos(f),Math.sin(f)*Math.sin(t)];let q=1;for(const p of P){const n=d[0]*p[0]+d[1]*p[1]+d[2]*p[2];if(n>0)q=Math.min(q,p[3]/n)}return[o[0]+d[0]*a*q,o[1]+d[1]*b*q,o[2]+d[2]*c*q]},26,14,m,{duz:true,al:(u,v)=>(noise(u*12,v*7,s)-.5)*.35})}
function atesHalka(k=1){const H=new Hacim(230*k,70*k,115*k,52*k,.26),r=rng(6);H.levha([0,2*k,0],[70*k,0,0],[0,0,52*k],M.KUL,{sil:(u,v)=>Math.hypot(u,v)>1,al:(u,v)=>{const q=Math.hypot(u,v);const c=noise(u*9,v*7,3);return c>.62||q<.35?[(c-.5)*.4,M.IS]:(c-.5)*.8}});
 for(let i=0;i<13;i++){const t=i/13*PI*2+r(-.12,.12);if(i==4)continue;tasTop(H,[Math.sin(t)*82*k,r(4,9)*k,Math.cos(t)*62*k],r(14,21)*k,r(10,16)*k,r(12,17)*k,i+20)}
 H.boru([-38*k,6*k,14*k],[24*k,13*k,-8*k],5*k,4*k,M.IS,{kirik:8*k});H.boru([36*k,6*k,16*k],[-20*k,15*k,-4*k],4.4*k,3.6*k,M.IS,{kirik:8*k});return H}
function cit(k=1,{s=1,n=6,ara:A=74}={}){const H=new Hacim((n*A+140)*k,150*k,60*k,130*k,.08),r=rng(s),P=[];for(let i=0;i<n;i++){const e=r(-.16,.16)+(i==n-2?.55:0),h=r(66,96)*(hash(i,3,s)<.22?.55:1);const a=[(i*A+r(-8,8))*k,0,r(-6,6)*k],b=[a[0]+Math.sin(e)*h*k,Math.cos(e)*h*k,a[2]];P.push([a,b]);H.boru(a,b,5.4*k,4.4*k,M.AHSAP,{s:i+s*9,kirik:9*k,doku:damar(i)})}
 for(const v of[.42,.78])for(let i=0;i<n-1;i++){const q=hash(i,v*99|0,s);if(q<.2)continue;const a=ara(...P[i],v),b=ara(...P[i+1],v);a[2]+=5*k;b[2]+=5*k;if(q<.5){const t=r(.4,.75),c=ara(a,b,t);c[1]-=(q<.35?26*t:4)*k;H.boru(top(a,[-9*k,0,0]),c,3.6*k,3.2*k,M.AHSAP,{s:i,kirik:12*k})}else H.boru(top(a,[-9*k,r(-2,2)*k,0]),top(b,[8*k,0,0]),3.6*k,3.4*k,M.AHSAP,{s:i})}return H}
// ---- yarı gömülü araba tekeri
function gomulu(k=1){const H=new Hacim(260*k,190*k,125*k,128*k,.12);teker(H,[0,34*k,0],nrm([.97,.10,-.22]),nrm([-.06,.96,-.27]),86*k,k*1.25,{s:8,kopuk:1});const o=[0,34*k,0];H.boru(top(o,[6*k,0,14*k]),top(o,[34*k,-14*k,92*k]),8*k,6*k,M.AHSAP,{kirik:12*k,s:4});return H}
// ---- balbal: yontulmuş taş levha; aşınmış sade yüz (kaş ve burun), kaftan yakası, belde iki elle tutulan kap
function balbal(k=1,{s=4,eg=.17}={}){const h=204,H=new Hacim(156*k,236*k,66*k,220*k,0),g=(d,w)=>Math.exp(-(d*d)/(w*w)),c=Math.cos(eg),n=Math.sin(eg);
 const bas=y=>{const q=(y-174)/29;return Math.abs(q)<1?28.5*Math.pow(1-Math.abs(q)**2.7,.40):0},gov=y=>y>146?0:y>124?22+20*Math.pow(kis((146-y)/22),.6):42-(124-y)*.03;const en=y=>Math.max(bas(y),gov(y),y>138&&y<158?20:0);
 const cz=(x,y,ax,ay,bx,by)=>{const dx=bx-ax,dy=by-ay,t=kis(((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy));return Math.hypot(x-ax-dx*t,y-ay-dy*t)},kol=(x,y,p,r,z)=>{const q=cz(x,y,...p)/r;return q<1?Math.pow(1-q*q,.35)*z:0};
 H.kabart((px,py)=>{const x0=px/k,y0=py/k;let x=x0*c-y0*n,y=x0*n+y0*c;if(y>204||y<-14)return null;const w=en(y)+(noise(y/17,x<0?2:6,s)-.5)*7+(noise(y/5,x<0?3:7,s)-.5)*2;const a=x/w;if(Math.abs(a)>=1)return null;const X=Math.abs(x);let z=(1-Math.abs(a)**5)*15;
  if(x>27&&y>134-(x-27)*1.3+(noise(x/6,3,s)-.5)*6&&y<150)return null;// kopmuş omuz
  if(y>146){const yk=1-kis(Math.hypot(x/25,(y-172)/27)**4);z+=5*yk;/*kaş kemeri*/z+=7.5*kis((184.5-y+X*.10)/1.5)*0;z+=6.5*g(y-(184-.012*X*X),3.4)*kis((23-X)/5);/*burun*/z+=8*kis((5.2-X*(1.25-(184-y)*.022))/2)*kis((185-y)/3)*kis((y-164)/2);/*göz oyuğu*/z-=4.5*g(X-11.5,6.5)*g(y-176.5,4.6);/*aşınmış ağız çizgisi*/z-=2.2*g(y-157.5,1.5)*kis((8.5-X)/3);/*bıyık izi*/z+=2.6*g(y-161.8+(X>3?(X-3)*.20:0),1.9)*kis((13-X)/4)}
  else{z+=Math.max(kol(x,y,[-31,122,-30,86],9,5),kol(x,y,[-30,86,-8,76],8,6),kol(x,y,[31,110,30,88],9,5),kol(x,y,[30,88,8,76],8,6));/*kap*/if(y>68&&y<100){const kw=y>88?8.5+(y-88)*.35:y>78?5.5:8;if(X<kw)z=Math.max(z,15+9.5-(y>97?1.5:0))}/*yaka*/const ya=cz(x,y,-17,142,9,104);if(ya<2.6)z-=3.6*(1-ya/2.6);/*kemer*/if(y>50&&y<60)z+=3.2;if(X<6&&y>47&&y<63)z+=3;if(x>-27&&x<-20&&y>14&&y<50)z+=3/*kın*/}
  z+=(fbm(x/24,y/19,s,2)-.5)*6;const ct=y<112?Math.abs(fbm(x/70+3,y/46,s+5,2)-.52):1;if(ct<.012)z-=4;const li=fbm(x/17,y/15,s+9,2);return[z*k,M.TAS,(fbm(x/26,y/30,s+2,2)-.5)*.5-(ct<.014?.35:0)-(y<18?.25:0)+(li>.60?.24:li<.36?-.16:0)]},-64*k,-14*k,88*k,220*k);return H}
// ---- keçeli direk
// f1,f2: iki keçenin dalga evresi; es: rüzgâr gücü farkı (0 = durağan çizim)
function direk(k=1,f1=0,f2=0,es=0){const H=new Hacim(330*k,340*k,60*k,326*k,0);let p=null;const P=t=>[(t*t*30-6*t)*k,t*292*k,0];for(let i=0;i<=8;i++){const q=P(i/8);if(p)H.boru(p,q,(6.6-i*.28)*k,(6.4-i*.3)*k,M.AHSAP,{s:3,doku:damar(3),kirik:i==8?10*k:0});p=q}
 for(const[t,n]of[[.93,3],[.72,3],[.70,3]])for(let i=0;i<n;i++){const c=P(t-i*.013);H.boru([c[0]-8*k,c[1]-2*k,3*k],[c[0]+8*k,c[1]+2*k,4*k],2.2*k,2.2*k,M.IP)}
 const b=(t0,L,g,n,s,F)=>{const o=P(t0),ky=1+es*.45;H.yuzey((u,v)=>[o[0]+u*L*k,o[1]-v*g*k*(1-.25*u)-u*u*26*k+Math.sin(u*6.4+n+v*.9-F)*15*ky*k*(.15+u)+es*u*u*9*k,Math.cos(u*6+n-F)*20*k*u+4*k],38,8,M.KECE,{sil:(u,v)=>u>.64+.38*noise(v*5.5,n,s)+(noise(v*22,u*4,s)-.5)*.06||fbm(u*5,v*2.4,s+4,3)>.67||v>1-.24*noise(u*9,n,s),al:(u,v)=>{const a=Math.sin(u*6.4+n+v-F)*.24+(noise(u*16,v*4,s)-.5)*.25;return v>.10&&v<.20||v>.74&&v<.84?[a,M.SUS]:a}})};
 b(.955,212,58,0,5,f1);b(.735,112,24,1.9,8,f2);return H}
module.exports={cadir,kagni,teker,ocak,ors,kazan,atesHalka,cit,gomulu,balbal,direk,tasTop,halka};
if(require.main===module){const HV=require('./hava.js'),path=require('path');const S=process.argv[2],hangi=process.argv[3]||'';
 const L={yatik:()=>cadir(1),iskelet:()=>cadir(.9,{tur:'iskelet',s:5}),kagni:()=>kagni(1),ocak:()=>ocak(1),ors:()=>ors(1),kazan:()=>kazan(1),halka:()=>atesHalka(1),cit:()=>cit(1),gomulu:()=>gomulu(1),balbal:()=>balbal(1),direk:()=>direk(1)};
 const YER={yatik:[340,400],iskelet:[1010,400],kagni:[1500,400],ocak:[330,850],ors:[640,850],kazan:[800,850],halka:[980,850],gomulu:[1180,850],balbal:[1340,850],direk:[1460,850],cit:[60,1050]};
 for(const hv of['H1','H2']){const t=new Q.T(),h=HV[hv],zm=hv=='H1'?['#8a6a86','#b98a86']:['#9a9a78','#c4b078'];const g=Q.rampa(zm,14);for(let y=0;y<Q.H;y++)for(let x=0;x<Q.W;x++)t.koy(x,y,g[y/Q.H*14|0]);
  for(const n in L){if(hangi&&!hangi.split(',').includes(n))continue;const o=L[n]();const b=boya(o,{L:hv=='H1'?[YER[n][0]>900?-.65:.65,.5,-.22]:[-.7,.52,.38],mlz:h.mz,rim:2,yuz:1,gur:.35,dg:.55,ort:.40,golge:110});const[x,y]=YER[n];for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++){const q=(j*b.w+i)*4;if(b.d[q+3])t.koy(x-b.ox+i,y-b.oy+j,[b.d[q],b.d[q+1],b.d[q+2]])}}
  Q.pngYaz(path.join(S,`oba_${hv}.png`),Q.W,Q.H,t.d)}}
