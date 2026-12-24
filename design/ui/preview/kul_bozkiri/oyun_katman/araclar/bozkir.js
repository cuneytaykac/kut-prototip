// Açık altın ova: 8_uzak_ova, 9_orta_ova ve otu. katman.js çağırır. Eski ova: KUT_OVA=v1 node katman.js uzak orta
// Ova uzağa doğru puslanır. Yol yalnız uzak ovada: orta ovanın sırtının ardına iner. Kül, tek tek alçak tümsek.
const O=require('./ortak.js'),{noise,rng,kis,sm,karis,R,by,D,Tuval,pnoise,karo,mod,UF,GY,hash}=O,RR=q=>q.map(R);
const RK={ot:RR(['#b48f47','#bd974a','#c69f4d','#d2ab54','#e0bc65','#efd187']),toprak:RR(['#b2904c','#be9c56','#caa961','#d5b56b','#dfc37b']),is:R('#a08044'),
 dik:RR(['#886d3b','#a68441','#bd9544','#d8ae52','#ecc768']),uc:R('#ffe9a2'),pus:R('#dfc88e'),
 kul:RR(['#75664a','#8d7c5a','#a4926b','#b8a57b','#c9b68a']),kulUc:R('#e2cd97'),kulDip:R('#7d6034'),yol:RR(['#947a4f','#a1875a','#ae9465']),iz:R('#775f3d'),yolUc:R('#f0da9c')};
const PUSU=.82;// ufuktaki pus
// yol: (satır, x) noktaları. Ufka yakın bölümü dağın eteği boyunca uzanır; oda boyunca dağ 0,05, ova 0,20 kaysa da yol eteğin altında kalır
const YN=[[685,1690],[688,1632],[691,1568],[695,1474],[699,1414],[704,1402],[711,1466],[719,1560],[729,1615],[740,1590],[752,1492],[765,1372],[779,1280],[800,1195]];
const yolX=y=>{let k=0;while(k<YN.length-2&&y>YN[k+1][0])k++;const P=i=>YN[kis(i,0,YN.length-1)],[y1,a]=P(k),[y2,b]=P(k+1),t=kis((y-y1)/(y2-y1)),e=y2-y1,m=i=>{const p=P(i-1),q=P(i+1);return(q[1]-p[1])/(q[0]-p[0])*e},t2=t*t,t3=t2*t;return(2*t3-3*t2+1)*a+(t3-2*t2+t)*m(k)+(3*t2-2*t3)*b+(t3-t2)*m(k+1)};
module.exports=function ova({ad,L,y0,y1,ust,tohum,kul,kenar,S,sayi}){const H=y1-ust,t=new Tuval(L,H,L),ot=new Tuval(L,H,L),boy=new Tuval(L,H,L),{N,F}=karo(L,1024),s1=q=>q+tohum,n=RK.ot.length,nk=RK.toprak.length,ps=RK.pus;
 const Zs=y=>{const p=(y-UF)/(GY-UF),z=1/(Math.max(p,.004)*.93+.07);return[p,z,z*150]},pusla=p=>PUSU*Math.pow(1-kis(p/1.02),1.45),P0=L==3840?3:2;
 const alan=(sx,sz,s,o)=>{const kat=Array.from({length:14},(_,j)=>P0*2**j);return(x,z,lnZ)=>{const w=sx/z,tt=Math.max(.02,Math.log2(L/w/P0));let top=0,tp=0;for(let j=Math.max(0,Math.ceil(tt-1));j<=tt+o&&j<14;j++){const i=j-tt,a=i<0?.5*sm(i+1):.5*Math.pow(.5,i)*(i>o-1?o-i:1);if(a<=0)continue;const P=kat[j];top+=a*pnoise(x*P/L,150*sx/(sz*L)*P*lnZ,s+j*17,P);tp+=a}return top/tp}};
 const fa=alan(620,58,tohum,5),fb=alan(420,46,tohum+209,4),fk=alan(210,24,tohum+417,4),kn=x=>kenar?y0+Math.round((N(x,1,520,1024,81)-.5)*14+(N(x,2,120,1024,82)-.5)*8+(N(x,3,28,1024,83)-.5)*4):y0;
 // yola uzaklık: yanda 1 = yolun kenarı. Yol yere yatık olduğundan dikine beşte bir kalınlıkta
 const YU=kenar?null:new Float32Array(L*H).fill(9);if(YU)for(let y=YN[0][0];y<y1+12;y+=.04){const x=yolX(y),g=2.4+42/Zs(y)[1],gy=Math.max(.75,g*.21);for(let j=Math.floor(-gy*1.4);j<=gy*1.4+1;j++)for(let i=Math.floor(-g*1.4);i<=g*1.4+1;i++){const Y=Math.floor(y)+j-ust,X=Math.floor(x)+i;if(Y<0||Y>=H||X<0||X>=L)continue;const e=Math.hypot((X+.5-x)/g,(Y+ust+.5-y)/gy);if(e<YU[Y*L+X])YU[Y*L+X]=e}}
 const yolU=(x,y)=>{const Y=Math.floor(y)-ust;return kenar||Y<0||Y>=H?9:YU[Y*L+mod(Math.floor(x),L)]};
 // ---- toprak ve kısa ot: tonlar birbirine yakın
 const yama=[];for(let y=y0-14;y<y1;y++){const[p,z,Z]=Zs(y),lz=Math.log(Z),sat=new Float32Array(L),h=pusla(p),g0=Math.min(p,1.15);yama[y]=sat;for(let x=0;x<L;x++){const a=fa(x,z,lz),g=a-kul+(N(x,y,11,3.2,s1(61))-.5)*.055+(N(x,y,3.3,1.7,s1(62))-.5)*.03;sat[x]=a-kul;if(y<kn(x))continue;
   const b=fb(x,z,lz),k=fk(x,z,lz),isk=.05-.035*g0-sm(kis((F(x,y,420,60,71+tohum,2)-.55)*14))*.045,bs=(v,m)=>kis(Math.floor(v*m+((by(x,y)-.5)*.5+(noise(x/4.2,y/2.6,5)-.5))*.4),0,m-1);let c;
   if(g>0){const v=.52+(k-.5)*.80+isk+(N(x,y,26,4.5,s1(65))-.5)*.26;c=RK.toprak[bs(v,nk)];if(N(x,y,15,3.4,s1(66))>.80&&p>.2)c=karis(c,RK.ot[3],.42);if(p>.3&&N(x,y,3.4,2,s1(64))>.88)c=karis(c,RK.is,.30)}else c=RK.ot[bs(.50+(b-.5)*.80+isk-(g>-.014?.10:0),n)];
   const X=mod(x,L);if(!kenar){const u=yolU(X,y),q=u+(N(x,y,9,3,s1(91))-.5)*.30;if(q<1){const iz=p>.12&&Math.abs(u-.58)<.19,orta=p>.16&&u<.24&&N(x,y,6,2.4,s1(92))>.40;if(!orta)c=iz?karis(RK.iz,RK.yol[1],.2):RK.yol[bs(.5+(N(x,y,13,3,s1(93))-.5)*.9,3)]}else if(q<1.3&&yolU(X,y+2)<1&&N(x,y,17,4,s1(94))>.42)c=karis(c,RK.yolUc,.55)}
   t.koy(x,y-ust,c);if(h>0)t.kars(x,y-ust,ps,h*(kenar?1:(yolU(X,y)<1.1?.30+.30*kis((700-y)/12):1)),7);if(kenar&&y-kn(x)<2)t.kars(x,y-ust,R('#f6dc98'),.55,4)}}
 // ---- kül tümsekleri: rüzgâr soldan eser, sol yanı yatık, sağı dik. Üstü ışıklı, dibi gölgeli
 const TM=[],r0=rng(tohum+700);for(let d=0;d<4000&&TM.length<sayi;d++){const q=r0(),y=kenar?y0+22+q*(y1-y0-40):y0+7+Math.pow(q,1.25)*(y1-y0-12),[p,z]=Zs(y),w=(kenar?r0(26,62):r0(34,78))/z**(kenar?.55:.92)*(r0()<.25?.6:1)*(kenar?.86:1),x=r0(L);if(y-w*.24<(kenar?kn(x|0)+3:y0+2)||[-1,-.5,0,.5,1].some(k=>yolU(x+k*w,y)<1.3||yolU(x+k*w,y-w*.2)<1.3))continue;
  if(TM.some(m=>Math.hypot((mod(x-m.x+L/2,L)-L/2)/(m.w+w),(y-m.y)/(kenar?46:15))<1.25))continue;if(yama[y|0][x|0]<-.05&&r0()<.7)continue;TM.push({x,y:Math.round(y),w,h:Math.max(2,w*r0(.24,.34)),s:d})}
 TM.sort((a,b)=>a.y-b.y);const kt=(m,u)=>{const v=u<.18?(u+1)/1.18:(1-u)/.82;return v<=0?0:m.h*(.80*Math.pow(Math.sin(v*1.5708),u<.18?2.1:1.6)+.20*Math.pow(Math.sin(v*1.5708),.8)*noise(u*2.2+9,m.s,5)+.13*sm(kis((v)*3))*Math.exp(-(((u+.36+.22*hash(m.s,1,2))/.20)**2)))};
 for(const m of TM){const[p]=Zs(m.y),q=Math.round(pusla(p)*8)/8,K=RK.kul.map(c=>karis(c,ps,q)),uc=karis(RK.kulUc,ps,q),dp=karis(RK.kulDip,ps,q),X0=Math.round(m.x),alt=u=>m.w*.075*Math.sqrt(Math.max(0,1-u*u))*(.7+.6*noise(u*4+7,m.s,6));
  for(let i=-Math.ceil(m.w*1.16);i<=m.w*1.24;i++){const u=i/m.w,h=Math.abs(u)<1?kt(m,u):0,a=Math.abs(u)<1?alt(u):0;
   // yere düşen gölge, sağa doğru
   {const v=(i-m.w*.10)/(m.w*1.10);if(Math.abs(v)<1){const b=(m.w*.07*Math.sqrt(1-v*v)+m.h*.12)*sm(kis((v+.75)/.7))*kis((1-v)/.4);if(b>=1)for(let j=0;j<=b+1;j++)t.kars(X0+i,m.y-ust+j,dp,.55*(1-j/(b+1.5)),4)}}
   {const v=(i-m.w*.55)/(m.w*1.15);if(Math.abs(v)<1)for(let j=-1;j<=m.w*.10;j++){const q2=(1-v*v)*(1-Math.abs(j-m.w*.03)/(m.w*.10+1));if(noise((X0+i)/13,(m.y+j)/2.1,m.s)>.42)t.kars(X0+i,m.y-ust+j,K[3],.62*q2,4)}}
   if(h<.35)continue;const eg=(kt(m,u+.05)-kt(m,u-.05))/(m.w*.10),yog=kis(h/(m.h*.30));for(let j=-Math.round(h);j<=a*yog;j++){const d=(j+h)/(h+a+.01);if(yog<1&&yog<by(X0+i,m.y+j)*.75+noise(i/3,j/2,m.s)*.25)continue;let v=.92-d*.66+eg*.28-(u>.3?(u-.3)*.34:0)+(noise((i+m.s*7)/7,(j+m.s)/2.2,8)-.5)*.30+(by(X0+i,m.y+j)-.5)*.16;if(m.h>7&&noise((i-j*2.2)/11,(j+h*.6)/1.9,m.s+4)>.66&&d>.16)v-=.12;
    let c=K[kis(Math.floor(v*K.length),0,K.length-1)];if(j+h<(m.h>8?1.6:1)&&u>-.72&&u<.62&&noise((i+99)/6,m.s,9)>.26)c=uc;t.koy(X0+i,m.y-ust+j,c)}}}
 const arkada=(x,y,h)=>TM.some(m=>{const dx=mod(x+h*.4-m.x+L/2,L)-L/2;return Math.abs(dx)<m.w*.92+h*.6&&y<=m.y+m.w*.03&&y>m.y-m.h-1});
 // ---- rüzgârda yatan ot: biçimi eskisi gibi, rengi açık
 const r=rng(tohum+40);let say=0;const kay={koy(x,y,c){ot.koy(x,y,c);const i=boy.ix(x,y);if(i>=0){const q=kis((kay.y-y)*8,0,255);boy.d[i]=boy.d[i+1]=boy.d[i+2]=q;boy.d[i+3]=255}}};
 const dik=(x,y,w,h,s,p)=>{const pq=Math.round(pusla(p)*.92*8)/8,mp=pq?RK.dik.map(c=>karis(c,ps,pq)):RK.dik,rm=pq?karis(RK.uc,ps,pq*.8):RK.uc;kay.y=y-ust;D.obek(kay,x,y-ust+r(-2,2),w,h,S.yel,mp,s,rm);say++};
 let mi=0;for(let y=y0+(kenar?-1:3);y<y1+16;){const[p,z]=Zs(y),h=(2.5+Math.min(p,1.25)*21)*(kenar?r(.9,1.45):1),sat=yama[Math.min(y|0,y1-1)];
  for(let x=r(0,10);x<L;x+=h*r(.55,1.7)){const q=sat[x|0],yg=N(x,y,150/z,26/z+7,3+tohum)*.65+N(x,y,44/z,12/z+4,9+tohum)*.35;if(q>.03||yg<(q>-.02?.56:.50)||y<kn(x|0)-2||yolU(x,Math.min(y,y1-1))<1||yolU(x+h*.6,Math.min(y,y1-1))<.8||arkada(x,y,h))continue;const sk=1-.42*kis((p-.35)*3);if(p>.5&&hash(x|0,y|0,3)<.20)continue;dik(x,y,h*r(.5,1),h*r(.6,1.15)*sk,(x*3+y*7)|0,p)}
  const dy=1.5+Math.min(p,1.2)*7;for(;mi<TM.length&&TM[mi].y<y+dy;mi++){const m=TM[mi],hb=(2.5+Math.min(p,1.25)*15);for(let k=0;k<(m.w>30?3:m.w>16?2:1);k++){const u=(hash(m.s,k,4)*2-1)*.95;dik(m.x+u*m.w,m.y+m.w*.09*Math.sqrt(1-u*u)+1.5,hb*r(.5,.85),hb*r(.40,.68),m.s*9+k,p)}}y+=dy}
 if(!kenar){for(let i=0;i<ot.d.length;i+=4)if(ot.d[i+3])for(let k=0;k<4;k++)t.d[i+k]=ot.d[i+k]}else{/* boy haritası yana 5 piksel yayılır: eğilen uç kendi dışındaki boş pikselde de doğru boyu okur */const b2=new Uint8Array(L*H);for(let y=0;y<H;y++)for(let x=0;x<L;x++){let m=0;for(let k=-5;k<6;k++){const i=(y*L+mod(x+k,L))*4;if(boy.d[i+3]&&boy.d[i]>m)m=boy.d[i]}b2[y*L+x]=m}for(let i=0;i<b2.length;i++){boy.d[i*4]=boy.d[i*4+1]=boy.d[i*4+2]=b2[i];boy.d[i*4+3]=255}ot.yaz(ad+'_ot.png');boy.yaz(ad+'_ot_boy.png')}
 t.yaz(ad+'.png');console.log(ad,'ot',say,'tümsek',TM.length)};
module.exports.yolX=yolX;
