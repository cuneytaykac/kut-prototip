// Gök, kül bulutu, tepe, ova, ot, kaya kesiti, çukur, uçuşan kül ve karakterler. Her şey ayrı katmana çizilir.
const Q=require('./hacim.js'),path=require('path'),fs=require('fs');const{noise,fbm,hash,rng,kis,sm,dalga,by,karis,R,W,H,Hacim,boya,MZ:M,T}=Q;
const GY=868,UF=684;
// saydam katman
class Kat extends T{
 // saydam üstüne de yazabilen karışım (basamaklı)
 ort(x,y,c,a){x|=0;y|=0;if(x<0||y<0||x>=W||y>=H||a<=0)return;const i=(y*W+x)*4,d=this.d,b=d[i+3]/255,o=a+b*(1-a);for(let k=0;k<3;k++)d[i+k]=(c[k]*a+d[i+k]*b*(1-a))/o;d[i+3]=o*255}
 orts(x,y,c,a,n=5){const q=Math.floor(kis(a)*n+by(x,y));if(q>0)this.ort(x,y,c,q/n)}
 res(b,x,y,cevir){x=Math.round(x);y=Math.round(y);for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++){const q=(j*b.w+(cevir?b.w-1-i:i))*4;if(b.d[q+3])this.koy(x+(cevir?-(b.w-1-b.ox):-b.ox)+i,y-b.oy+j,[b.d[q],b.d[q+1],b.d[q+2]])}}
 ustune(k){for(let i=0;i<W*H;i++){const a=k.d[i*4+3]/255;if(a)this.ort(i%W,i/W|0,[k.d[i*4],k.d[i*4+1],k.d[i*4+2]],a)}}}
const bas=(v,n,x,y,g=.5)=>kis(Math.floor(v*n+((by(x,y)-.5)*.5+(noise(x/4.2,y/2.6,5)-.5)*1)*g),0,n-1);
// bakış noktasına toplanan bulut örtüsü: ince kenarı ışıklı, kalın yeri koyu
function ortu(t,{gx,gy,x0=gx,y1=UF-40,m,esik,olc=1,s=1,kal=4.2,kaz=5,yan=1,alt=60,parla=.5,yay=[520,330],ad=1}){m=m.map(R);const n=m.length,uf=UF+70;
 const D=(x,y)=>{const p=(uf-y)/uf;if(p<=.02)return-1;let X=(x-x0)/p*olc,Z=300*olc/p;const wx=(fbm(X/260,Z/150,s+20,3)-.5)*230,wz=(fbm(X/230+9,Z/140,s+21,3)-.5)*110;X+=wx;Z+=wz;const b=fbm(X/520+3,Z/190,s,5);let q=0,a=.5,f=1;for(let i=0;i<4;i++){q+=a*(1-Math.abs(2*noise(X/150*f+i*7,Z/78*f+i*3,s+5+i)-1));a*=.52;f*=2.1}return b*.76+q*.25-esik(x,y)-(ad?kis(.535-fbm(X/620+3+ad,Z/260,s+70,2),0,.06)*1.2:0)};
 for(let y=0;y<y1;y++)for(let x=0;x<W;x++){const d=D(x,y);if(d<=0)continue;const dx=gx-x,dy=gy-y,L=Math.hypot(dx,dy)||1,k=9+7*(uf-y)/uf,e=D(x+dx/L*k,y+dy/L*k);const g=Math.exp(-Math.hypot(dx/yay[0],dy/yay[1]));let v=.62-kis(d*kal)*.62*yan+(d-e)*kaz+g*parla;const i=bas(v,n,x,y,.45),a=(y1-y)/alt;if(a>=1)t.koy(x,y,m[i]);else t.orts(x,y,m[i],a,6)}}
// kül perdesi: buluttan eğik inen donuk şeritler
function perde(t,{c,x0,x1,y0,y1,guc=.5,eg=.42,s=1,sik=1}){c=R(c);for(let y=y0;y<y1;y++)for(let x=Math.max(0,x0-300);x<Math.min(W,x1+300);x++){const u=(x+(y-y0)*eg),q=(u-x0)/(x1-x0);if(q<0||q>1)continue;const f=noise(u/(64/sik),y/520,s)*.6+noise(u/(23/sik),y/300,s+3)*.4,v=(f-.34)*2.1*Math.sin(q*Math.PI)**.6*Math.min(1,(y-y0)/60)*Math.min(1,(y1-y)/150);if(v>0)t.kars(x,y,c,Math.min(1,v)*guc,7)}}
// alçak tepeler
function tepe(t,{f,m,rim,gx=W/2,yayi=240,yon=0,pus,pg=.6,s=1,dip=UF+14}){m=m.map(R);const n=m.length;pus=R(pus);rim=R(rim);for(let x=0;x<W;x++){const h=f(x);if(h<=0)continue;const e=(f(x+7)-f(x-7))/14,y0=Math.ceil(dip-h);for(let y=y0;y<dip+4;y++){const d=y-y0;let v=.55-e*yon*1.6+(fbm(x/90+y/60,y/22,s,3)-.5)*.7-d/h*.12;const ry=Math.exp(-Math.abs(x-gx)/yayi);if(d<1&&ry>.35&&noise(x/17,1,s)+noise(x/4,2,s)*.4>.86)t.koy(x,y,karis(m[n-1],rim,ry*.7));else t.koy(x,y,m[bas(v,n,x,y,.35)]);t.kars(x,y,pus,kis((d-h*.2)/(h*.9))*pg,6)}}}
// ---- ot
// küçük öbek: çizgi değil, tepesi tırtıklı kütle
function obek(t,x,y,w,h,eg,m,s,rim,az=1){const n=m.length;for(let i=-w;i<=w;i+=1){const u=i/w,c=i>>1,hh=h*Math.pow(1-u*u,.55)*(.5+.62*hash(c+s*31,3,s))*az;for(let k=0;k<hh;k++){const q=k/hh,X=x+i+eg*k*k/h*.9+eg*k*.25,Y=y-k*(1-Math.min(.35,Math.abs(eg)*.22)*q);const v=.12+q*.72+(hash(c,7,s)-.5)*.34-(u*Math.sign(eg)>0?.08:0);t.koy(X,Y,rim&&q>.8&&hash(c,9,s)<.42?rim:m[kis(Math.floor(v*n),0,n-1)])}}}
// büyük tutam: dolgun yaprak, dipten uca açılır
function tutam(t,x,y,h,eg,m,s,{n=16,en=.42,rim=null,kal=3,az=.35}={}){m=m.map(R);if(rim)rim=R(rim);const r=rng(s),N=m.length,L=[];for(let i=0;i<n;i++)L.push([r(-1,1),r(.5,1.05),r(-.32,.32),r()]);L.sort((a,b)=>b[1]-a[1]);L.forEach(([u,b,e,p],i)=>{const hh=h*b*(1-.35*u*u),g=eg*(.55+b*.6)+u*.34+e,ton=(i/n)*.45+p*.2;let px=null;const K=Math.ceil(hh*1.2);for(let k=0;k<K;k++){const q=k/K,X=x+u*h*en*.5*(1-q*.1)+g*hh*(q*q*.8+q*.12),Y=y-hh*(q-Math.min(.45,Math.abs(g)*.3)*q*q),w=Math.max(1,kal*(1-q*.85));const c=rim&&p<az&&q>.55?rim:m[kis(Math.floor((ton+q*.42)*N),0,N-1)];for(let j=0;j<w;j++)t.koy(X+j-w/2,Y,c)}})}
// ---- ova: uzağa toplanan geniş ot ve kül yamaları, ortada dağa giden teker izi
function ova(t,S,{y0,y1,iz,sakin=[640,1340],s=1,kul=.5}){const mo=S.ovaOt.map(R),mk=S.ovaKul.map(R),ps=R(S.pus),n=mo.length,nk=mk.length,is=R(S.ovaIs),gx=S.gx,dg=S.dagX;
 for(let y=y0;y<y1;y++){const p=(y-UF)/(GY-UF),z=1/(p*.93+.07);for(let x=0;x<W;x++){const X=(x-dg)*z,Z=z*150;const a=fbm(X/300+9,Z/88,s,4),b=fbm(X/210+3,Z/60+5,s+9,4),k=fbm(X/140,Z/40,s+17,3);let v=.52+(b-.5)*.95+S.ovaIsik(x,p);const g=a-kul+(noise(x/11,y/3.2,s+61)-.5)*.055+(noise(x/3.3,y/1.7,s+62)-.5)*.03;let c;
   if(g>0){v=.40+(k-.5)*1.1+kis(g*7)*.26+S.ovaIsik(x,p);const dl=noise(X/34+Z/60,Z/7.5,s+63);v+=(dl-.5)*.62;c=mk[bas(v,nk,x,y,.4)];if(k>.565)c=karis(c,is,k>.62?.60:.34);else if(noise(x/3.1,y/1.8,s+64)>.86-.05*p&&p>.12)c=karis(c,is,.5)}else c=mo[bas(v-(g>-.014?.22:0),n,x,y,.4)];
   if(iz){const q=iz(p),d=x-q[0],yr=q[1],ge=q[2];for(const e of[-1,1]){const f=d-e*yr+(noise(y/7,e+3,s)-.5)*ge*.9;if(Math.abs(f)<ge&&noise(x/50,y/14,s+31)>.24)c=karis(c,is,.55);else if(f>=ge&&f<ge*1.55&&p>.2)c=mk[nk-1]}}
   t.koy(x,y,c);const h=Math.pow(1-kis(p/.62),1.7)*S.pusG;if(h>0)t.kars(x,y,ps,h,7)}}
 // ot öbekleri: uzaktan yakına
 const mt=S.ot.map(R),r=rng(s+40);for(let y=y0+3;y<y1-2;){const p=(y-UF)/(GY-UF),z=1/(p*.93+.07),h=2.5+p*21,pq=Math.pow(1-kis(p/.8),1.3)*Math.min(1,S.pusG*1.1),mp=pq>.03?mt.map(c=>karis(c,ps,Math.round(pq*8)/8)):mt,rm=pq>.03?karis(S.otUc,ps,Math.round(pq*8)/8):R(S.otUc);
  for(let x=r(-20,10);x<W+20;x+=h*r(.8,2.6)){const X=(x-dg)*z,Z=z*150,q=fbm(X/300+9,Z/88,s,4)-kul,yg=noise(X/120,Z/26,s+3);if(q>.004||yg<.40)continue;const sk=x>sakin[0]&&x<sakin[1]?1-.55*kis((p-.35)*3):1;if(sk<.9&&hash(x|0,y,3)<.45)continue;module.exports.obek(t,x,y+r(-2,2),h*r(.5,1.0),h*r(.6,1.15)*sk,S.yel,mp,(x*3+y*7)|0,rm)}y+=1.5+p*7}}
// kül yığını: nesnenin dibini gömer
function yigin(t,x,y,w,h,S,s=1){const m=S.kulYigin.map(R),n=m.length;for(let i=-w;i<w;i++){const u=i/w,hh=h*Math.pow(1-u*u,1.1)*(.55+.7*noise((x+i)/36,s,4))+1;for(let j=-Math.round(6*(1-u*u));j<hh;j++){const d=hh-j;const v=.86-d/h*.62-u*S.yon*.28+(noise((x+i)/17,j/5,s)-.5)*.35;const lk=fbm((x+i)/19,(y-j)/8,s+5,2),km=noise((x+i)/4.2,(y-j)/3,s+6);let c=m[bas(v-(lk>.55?.22:0),n,x+i,y-j,.4)];if(d<1.3&&noise((x+i)/15,2,s)>.5)c=karis(m[n-1],R(S.kulUc),.7);if(km>.80&&d>2)c=karis(R(S.ovaIs),m[0],.4);t.koy(x+i,y-j,c)}}}
// nesnenin ovaya düşen gölgesi
function golge(t,b,x,y,kx,ky,c,a=.5,cevir){c=R(c);const N=b.h*ky|0;for(let j=1;j<N;j++){const h=j/ky;for(let i=-b.w;i<b.w*2;i++){const X0=i-h*kx,yy=b.oy-h|0;const X1=cevir?b.w-1-X0:X0;if(X1<0||X1>=b.w||yy<0||!b.d[(yy*b.w+(X1|0))*4+3])continue;const X=x-(cevir?b.w-1-b.ox:b.ox)+i|0,Y=y+j|0;if(Y<GY-1)t.kars(X,Y,c,a*(1-.55*j/N),4)}}}
// ---- yar yüzü: rüzgârın oyduğu toprak ile arasından çıkan kırık kaya sofraları (tuğla sırası değil)
const SR=(()=>{const r=rng(23),a=[-80];const h=[62,22,88,34,70,18,104,40,58,26,92,30,76,20,66,36,96];for(let k=0;k<34;k++)a.push(a[k]+h[k%h.length]*r(.85,1.15));return a})();
const sert=k=>k%2===1;const sinir=(k,x,s)=>SR[k]+(noise(x/150,k*3.1,s)-.5)*30+(noise(x/38,k*1.7,s+1)-.5)*11+(noise(x/9,k,s+2)-.5)*4;
const BL=new Map();function yuzler(k,c,s){const id=k*4001+c*13+s*77777;let b=BL.get(id);if(!b){const h=q=>hash(k*31+c,q,s);b={g:(h(1)-.5)*.9,e:(h(2)-.6)*.8,k:h(3)*9,a:(h(4)-.5)*.36,j:h(5)<.5};BL.set(id,b)}return b}
function tabakaBul(x,y,s){const Y=y-500+x*.035;let k=0;while(k<SR.length-2&&sinir(k+1,x,s)<=Y)k++;const u=sinir(k,x,s),v=sinir(k+1,x,s);return[k,Y-u,v-Y,v-u]}
function kayaZ(x,y,s){const[k,ust,alt,h]=tabakaBul(x,y,s);
 if(sert(k)){const X=x+(noise(y/7,k,s+4)-.5)*12+y*.12,w=120+hash(k,1,s)*110;let c=Math.floor(X/w);const L=q=>(q+(hash(q,k,s+3)-.5)*.7)*w;if(X<L(c))c--;else if(X>=L(c+1))c++;const xl=L(c),xr=L(c+1),A=yuzler(k,c,s),B=yuzler(k,c+7001,s),m=(xl+xr)/2;let z=Math.min(A.k+A.g*(X-m)*.22+A.e*(ust-h/2)*.7,B.k+5-B.g*(X-m)*.30+B.e*(ust-h/2)*.9);const e=Math.min(ust*1.2,alt,A.j?X-xl:99,yuzler(k,c+1,s).j?xr-X:99);z=kis(z,-6,16)+17-(e<6?(6-e)**2*.22:0);return[z,e,A.a+.10,1]}
 // yumuşak tabaka: topaklı toprak, seyrek gömülü taş
 let z=(fbm(x/62,y/30,s+6,2)-.5)*24+(noise(x/17,y/11,s+7)-.5)*5,a=(fbm(x/60,y/22,s+8,2)-.5)*.5,t=0;const G=58,V=40,ci=Math.floor(x/G),cj=Math.floor(y/V);for(let i=-1;i<2;i++)for(let j=-1;j<2;j++){const id=(ci+i)*911+(cj+j);if(hash(id,1,s)>(y>GY?.12:.22))continue;const ox=(ci+i+.2+.6*hash(id,2,s))*G,oy=(cj+j+.2+.6*hash(id,3,s))*V,r=6+hash(id,4,s)*13,an=Math.atan2(y-oy,(x-ox)/1.35),rr=r*(.82+.3*noise(an*1.6+5,id,s)),dd=Math.hypot((x-ox)/1.35,y-oy)/rr;if(dd<1){const fz=Math.min(1-(x-ox)/r*.35,1.05+(x-ox)/r*.3-(y-oy)/r*.4,1.25-(y-oy)/r*-.5)*r*.62-dd*dd*r*.35;if(fz+4>z*.4){z=8+fz;t=1;a=(hash(id,5,s)-.5)*.3+.1}}else if(dd<1.18)a-=.22}
 z-=Math.max(0,8-ust)*.9;return[z,99,a-(ust<7?.22:0),t]}
// yer: parça [x0,x1,üst]; basamaklı yan yüz, üstünde kirli kül örtüsü
function yer(S,D){const Y0=520,Hm=new Hacim(W,H-Y0,0,H-Y0,0),P=D.parca;const ust=P.map(([a,b,y],i)=>x=>y+dalga(x,40+i*7,110,2.4,17,1.1));
 const yan=(y,i,x)=>{const[k,u,v]=tabakaBul(x,y,31),yu=q=>sert(q)?-11-hash(q,i,7)*9:4+hash(q,i,7)*13,t=kis((7-v)/7)*.9;return yu(k)*(1-t)+yu(k+1)*t+(noise(y/17,i,4)-.5)*13+(noise(y/6,i,3)-.5)*5};
 const f=(x,py)=>{const y=H-py;let en=null;for(let i=0;i<P.length;i++){const[a,b,t,o={}]=P[i],sy=ust[i](x);if(y<sy)continue;const d=y-sy,ag=o.ag||0;let xl=a+(a>0?yan(y,i*2,a)*Math.min(1,d/24)-(d<24?8-d*.3:0)-Math.pow(d,1.15)*ag:-99),xr=b+(b<W?-yan(y,i*2+1,b)*Math.min(1,d/24)+(d<24?8-d*.3:0)+Math.pow(d,1.15)*ag:99);if(y>GY&&t<GY){xl=Math.max(xl,a-GY*ag);if(D.duz)continue}if(x<xl||x>xr)continue;const du=Math.min(a>0?x-xl:99,b<W?xr-x:99);
   const c=8+9*noise(x/38,i,17)+noise(x/6,y/6,19)*5+(du<14?-3:0);const on=t<GY?14:0;let q;
   if(d<c){const st=fbm(x/70+i*9,d/26,33,3),km=noise(x/5.5,y/4,72);q=[on+16+9*(1-Math.exp(-d/4))-Math.max(0,d-c+4)*1.6+(noise(x/12,y/6,8)-.5)*5,st>.555||km>.84&&d>2?M.IS:M.KUL,(noise(x/26,d/7,9)-.5)*.7+(d<3?.12:-.12)-d/c*.25]}
   else{const[z,e,al,tas]=kayaZ(x,y,31),dr=kis((y-GY)/210);const tp=26+18*noise(x/60,i+5,23);if(t>=GY&&d<tp&&fbm(x/24,y/18,41,2)>.36){q=[on+7+(fbm(x/19,y/12,6,2)-.5)*12,M.TOPRAK,(noise(x/9,y/6,2)-.5)*.5-(d<c+9?.38:.05)]}else q=[on+z+(noise(x/5,y/4,3)-.5)*1.6,tas?M.TAS:M.TOPRAK,al-(d<c+9?.38:0)-dr*.42-(y>GY+14?.10:0)]}
   q[0]-=du<10?(10-du)**2*.13:0;if(!en||q[0]>en[0])en=q}return en};
 Hm.kabart(f,0,0,W,H-Y0);return{h:Hm,y0:Y0,ust,b:boya(Hm,{L:S.Lyer||S.L,mlz:S.mz,rim:2,rimEsik:13,rimAz:.40,rimUst:H-GY-26,sar:1,yuz:0,gur:.35,ek:(x,y,l,a)=>{const g=GY-(H-y);const q=kis((-g-20)/120);const u=kis((-g-6)/26);return g>0?null:[l*(1-u*.93)-u*.05,(a-.38)*(1-.45*u)+.38-u*.10-q*.20]},dg:.62,ort:S.ortYer||.42,dolgu:S.dolgu,golge:60,isik:S.yerIsik||1,ty:Y0,aoR:[3,8,18,34]})}}
// çukur: arka dudak, birkaç sıra koyu duvar, sonra dipsiz karanlık
function cukur(t,S,a,b){const m=S.mz[M.TOPRAK].g,bo=R(S.bosluk),r=S.mz[M.TOPRAK].k;for(let x=a-40;x<b+40;x++){const y0=GY-9+dalga(x,44,46,4,9,2);for(let y=Math.ceil(y0);y<H;y++){const d=y-y0;if(d<2){t.koy(x,y,karis(S.mz[M.KUL].i[1],S.mz[M.KUL].g[3],.4));continue}const[z,e,al]=kayaZ(x*1.3+500,y*1.3+90,9);const v=.62-d/86+(z/26-.3)*.35-(e<3?.25:0)-(d<9?.12:0);const q=bas(kis(v),5,x,y,.4);t.koy(x,y,v<=.03?bo:karis(m[Math.max(0,q-1)],bo,kis(d/92)*.9))}}}
// taş ve kömür serpintisi
function serpinti(t,S,ust,r,n,{x0=0,x1=W,atla=[]}={}){for(let k=0;k<n;k++){const x=r(x0,x1);if(atla.some(([a,b])=>x>a-14&&x<b+10)||noise(x/80,1,21)<.46)continue;const w=r(5,15),h=w*r(.45,.7),y=ust(x)+r(0,5);const H1=new Hacim(w*2+6,h*2+6,w+3,h+3,0);require('./oba.js').tasTop(H1,[0,0,0],w*.62,h*.62,w*.5,k+7,r()<.72?M.IS:M.TAS);const b=boya(H1,{L:S.L||[.1,.6,-.1],mlz:S.mz,rim:1,rimEsik:2,golge:0,ao:0,temiz:0});t.res(b,x,y)}}
// ---- uçuşan, ışığı tutan kül
function ucusan(t,S,s=1,n=190){const r=rng(s),c=S.zerre.map(R);for(let k=0;k<n;k++){let x=r(W),y=r(10,GY-10);if(r()<.5){x=S.gx+(r()+r()-1)*620;y=S.gy+(r()+r()-1)*380}if(y<10||y>GY-8||x<0||x>W)continue;const sk=x>S.sakin[0]&&x<S.sakin[1]&&y>650;const z=r(),b=sk?1:z>.93?4:z>.74?3:z>.36?2:1,q=c[kis(Math.floor(r()*c.length*(1-.4*Math.exp(-Math.hypot(x-S.gx,y-S.gy)/500))),0,c.length-1)];
  if(b==1)t.ort(x,y,q,.75);else if(b==2){t.koy(x,y,q);t.koy(x+1,y,q);if(z>.6)t.koy(x+1,y+1,karis(q,S.pus,.35))}else{const e=r(-1,1);for(let i=0;i<b+1;i++)for(let j=0;j<b-1;j++)if(!(i==0&&j==0||i==b&&j==b-2))t.koy(x+i,y+j+(i*e|0),j==0?q:karis(q,S.ovaIs,.35))}}}
module.exports={GY,UF,Kat,ortu,perde,tepe,obek,tutam,ova,yigin,golge,yer,cukur,serpinti,ucusan,bas};
