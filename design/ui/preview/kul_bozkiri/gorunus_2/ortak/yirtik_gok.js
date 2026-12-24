// 3 · Yırtık gök: sakin petrol bulut örtüsü ve dağın arkasında tek, temiz bir yırtık. node yirtik_gok.js 3 → sky.png, sun.png (dağla birlikte kayar)
const{kis,sm,adim,kar,mod,hash,rng,karo,pn,karis,by,ton,ara,T}=require('./t.js');const no=process.argv[2]||'3',C=require(`./renk_${no}.js`).gok,CIK=`${__dirname}/../${no}/steppe/`,Y=(a,t)=>t.yaz(CIK+a+'.png'),{N,F}=karo(0,0),z0=Date.now();
const gecis=(D,v)=>{for(let i=0;i<D.length-1;i++)if(v<=D[i+1][0]||i===D.length-2)return karis(D[i][1],D[i+1][1],kis((v-D[i][0])/(D[i+1][0]-D[i][0])))};
{const t=new T(1920,1200);for(let y=0;y<1200;y++)for(let x=0;x<1920;x++){const q=Math.round((y-224+(by(x,y)-.5)*22)/600*46)/46;t.koy(x,y,gecis(C.gecis,q))}Y('sky',t)}
const W=2240,H=900,UF=832,CX=1267,CY=560;// UF: ufuk, C: yırtığın ortası
// kabarık bulut: küre küre, iki kez küçülen; alanı yatık
const top=(g,s,ez,yum)=>{const C0=new Map(),al=(i,j)=>{const k=i*4096+j;let v=C0.get(k);if(!v){v=[(i+hash(i,j,s))*g,(j+hash(i,j,s+1))*g*ez,g*(.55+.55*hash(i,j,s+2)),hash(i,j,s+3)];C0.set(k,v)}return v};return(x,y)=>{const ci=Math.floor(x/g),cj=Math.floor(y/(g*ez));let b=0;for(let j=-2;j<=2;j++)for(let i=-2;i<=2;i++){const c=al(ci+i+50,cj+j+50),dx=x+50*g-c[0],dy=(y+50*g*ez-c[1])/ez,q=c[2]*c[2]-dx*dx-dy*dy;if(q>0){const v=Math.sqrt(q)*(.8+.4*c[3]);if(yum)b+=v*v*v;else if(v>b)b=v}}return yum?Math.cbrt(b):b}};
const T1=top(300,11,.52,1),T2=top(118,23,.62,1),T3=top(46,37,.75,1),T4=top(20,53,.85);
// yırtık: dağın arkasında geniş, yukarı sola doğru incelen eğri bir çatlak. Değer: içeride eksi (piksel uzaklığı gibi)
const YOL=[[[CX+30,UF+40,330],[CX+24,770,262],[CX-4,690,200],[CX-60,615,136],[CX-140,552,74],[CX-230,512,20]],[[CX+20,690,130],[CX+260,632,88],[CX+520,590,56],[CX+800,560,28],[CX+1000,548,8]]];
const yir=(x,y)=>{let s=1e9;for(const yol of YOL){let d=1e9;for(let i=0;i<yol.length-1;i++){const[a,b,r]=yol[i],[c,e,t]=yol[i+1],vx=c-a,vy=e-b,u=kis(((x-a)*vx+(y-b)*vy)/(vx*vx+vy*vy));d=Math.min(d,Math.hypot(x-a-vx*u,y-b-vy*u)-kar(r,t,u))}const h=Math.max(70-Math.abs(s-d),0)/70;s=Math.min(s,d)-h*h*17}return s};
{const t=new T(W,H),h=new Float32Array(W*H),D=new Float32Array(W*H);
 for(let y=0;y<H;y++)for(let x=0;x<W;x++){const wx=x+(N(x,y,210,130,5)-.5)*80,wy=y+(N(x,y,210,130,7)-.5)*54,i=y*W+x;h[i]=T1(wx,wy)*.80+T2(wx,wy)*.42+T3(wx,wy)*.10;D[i]=yir(x,y)}
 const Z=(x,y)=>h[kis(y,0,H-1)*W+kis(x,0,W-1)];
 // bulut kalınlığı: biçimin uzaklığı + yatık, yırtık dokular. 0'ın altı açıklık, 1 kalın örtü. Top top kabarık yok
 const K=new Float32Array(W*H);for(let y=0;y<H;y++)for(let x=0;x<W;x++){const wx=x+(N(x,y,260,120,81)-.5)*150,wy=y+(N(x,y,260,90,82)-.5)*46+(x-CX)*.05,b1=F(wx,wy,430,84,83,3)-.5,b2=F(wx,wy,150,24,84,3)-.5,d=D[y*W+x];K[y*W+x]=(d+(b1*190+b2*74)*kis(.55+d/160))/190}
 // kalın yeri petrol-kum, ışığa bakan ince kıyısı altın. Dağın tam arkası açık kalır
 const serit=(t,x,y,L,g)=>{const wx=x+(N(x,y,240,60,91)-.5)*120,wy=y+(N(x,y,420,200,92)-.5)*60+(x-CX)*.06,q=F(wx,wy,760,46,93,4)-.055*Math.exp(-Math.pow(L/210,2))-.05*adim(UF-150,UF-40,y),k=adim(.535,.60,q);if(k<=0)return;const v=kis(k*1.05-.06),n=C.serit.length-1,s=v*n+(by(x,y)-.5)*.5,a=kis(Math.floor(s),0,n),c=karis(C.serit[a],C.serit[Math.min(n,a+1)],kis(Math.round((s-a)*2)/2)),o=Math.round((adim(0,.30,k)*.88*g+(by(x,y)-.5)*.10)*12)/12;if(o>0)t.koy(x,y,c,Math.min(.92,o))};
 const KV=(x,y)=>K[kis(y|0,0,H-1)*W+kis(x|0,0,W-1)];
 for(let y=0;y<H;y++)for(let x=0;x<W;x++){const i=y*W+x,kl=K[i],d=kl<=0?Math.min(-1,kl*190):Math.max(1,kl*190),alt=adim(UF-150,UF-6,y);// alt: ufka inen etek, orada duvar incelir
  const dx=(Z(x+3,y)-Z(x-3,y))*.12+(Z(x+9,y)-Z(x-9,y))*.03,dy=(Z(x,y+3)-Z(x,y-3))*.12+(Z(x,y+9)-Z(x,y-9))*.03,l=Math.sqrt(dx*dx+dy*dy+1),nx=-dx/l,ny=-dy/l;
  let ux=CX-x,uy=CY+60-y;const L=Math.hypot(ux,uy)||1;ux/=L;uy/=L;
  if(d<0){// içerisi: açık altın gök; ufka ve kıyıya doğru koyulaşır
   const q=kis(-d/100),v=kis(q*1.02-adim(180,560,L)*.30+(N(x,y,300,60,31)-.5)*.10);const n=C.yarik.length-1,s=(1-v)*n+(by(x,y)-.5)*.55,k=kis(Math.round(s*2)/2,0,n),a=Math.floor(k);t.koy(x,y,karis(C.yarik[a],C.yarik[Math.min(n,a+1)],k-a));serit(t,x,y,L,1);continue}
  // duvar: gölge tonu yukarıdan, ışık yırtıktan
  const y0=1-.5*adim(UF-430,UF-130,y),golge=kis(.40+((-ny)*.15+nx*.05*kis((CX-x)/200,-1,1))*y0+(h[i]-88)*.0017*y0-(1-y/UF)*.10+(N(x,y,620,260,12)-.5)*.26+alt*.26+.12*Math.exp(-L/420));let c=ton(C.govde,golge,x,y,.6);
  // ince yer ışığı geçirir (açık altın), kalınlaştıkça kum, sonra petrol. Işığa bakan yüz hafif aydınlık, altı gölgeli
  if(kl<1.7){const eg=KV(x-ux*16,y-uy*16)-kl,al=KV(x,y+14)-KV(x,y-14),v=kis(kl/1.35-(-eg)*.0+kis(-eg,-.30,.30)*-.55+al*.22+(N(x,y,520,150,85)-.5)*.12),n=C.ortu.length-1,s=v*n+(by(x,y)-.5)*.50,k=kis(Math.round(s*2)/2,0,n),a=Math.floor(k),r=karis(C.ortu[a],C.ortu[Math.min(n,a+1)],k-a);
   c=karis(r,c,Math.round(kis(adim(.95,1.7,kl)+(by(x,y)-.5)*.10)*14)/14)}
  // ufuktaki açık şerit: yırtığa yakın altın, uzakta yeşilimsi
  if(alt>0){const u=Math.exp(-Math.abs(x-CX)/400),S=karis(C.govde[7],C.yarik[2],kis(u*1.25)),a=Math.round((alt*(.16+.74*u)+(by(x,y)-.5)*.08)*14)/14;c=karis(c,S,kis(a))}
  t.koy(x,y,c);if(kl<1.1)serit(t,x,y,L,1-adim(.6,1.1,kl))}
 for(let x=0;x<W;x++)for(let y=UF+4;y<H;y++){const i=t.i(x,y);t.d[i+3]=0}
 Y('sun',t)}
console.log('yırtık gök',no,Date.now()-z0,'ms');
