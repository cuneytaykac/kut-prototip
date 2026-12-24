// node ova.js : iki ova şeridi (sakin, geniş biçimler) ve arada puslu oba. Ot öbeği halısı yok; ot yalnız yama kenarlarında, seyrek.
const O=require('./ortak.js'),{rng,kis,sm,karis,R,by,noise,Tuval,pnoise,karo,mod,hash,boya,MZ:M,mlz,puslaM}=O,PL=require('./palet.js'),D=O.D;
const UF=600,YK=1006;// ufuk ve yakın kenar (temel kamera pikseli)
const Zs=y=>{const p=Math.max(.004,(y-UF)/(YK-UF));return[p,1/(p*.94+.06)]};
function alan(L,sx,sz,s,o,P0=2){const kat=Array.from({length:14},(_,j)=>P0*2**j);return(x,z)=>{const w=sx/z,tt=Math.max(.02,Math.log2(L/w/P0)),l=Math.log(z);let a0=0,n=0;for(let j=Math.max(0,Math.ceil(tt-1));j<=tt+o&&j<14;j++){const i=j-tt,a=i<0?.5*sm(i+1):.5*Math.pow(.5,i)*(i>o-1?o-i:1);if(a<=0)continue;const P=kat[j];a0+=a*pnoise(x*P/L,sx/sz*L/ sx*P/L*9*l,s+j*17,P);n+=a}return a0/n}}
// Yer üç malzeme: kuru saman, kül, yanmış anız. Kenarları ot saçağı; külün içinde rüzgâr izi; anızda sıra sıra sap dipleri.
function ova({ad,L,ust,y1,tohum,kul,kenar,yan=.635}){const H=y1-ust,t=new Tuval(L,H,L),{N}=karo(L,1024),S=PL.saman.map(R),K=PL.kul.map(R),Y=PL.yanik.map(R),ps=R('#efe2ad'),KU=R(PL.kulUst),KG=R(PL.kulGolge),AN=PL.aniz.map(R),UC=R(PL.samanUc),DIP=R(PL.samanDip),mp=[...PL.saman.slice(0,3)].map(R);
 const fa=alan(L,1500,70,tohum,5),fb=alan(L,900,40,tohum+50,3),fy=alan(L,1900,16,tohum+130,4),fr=alan(L,420,30,tohum+170,2),fs=alan(L,330,3.2,tohum+210,3),fi=alan(L,70,2.2,tohum+230,2),A=new Float32Array(L*H),C=new Uint8Array(L*H).fill(9),sn=(x,y)=>y<0||y>=H?9:C[(y|0)*L+mod(x|0,L)];
 const kn=x=>kenar?ust+10+(N(x,1,900,1024,81)-.5)*16+(N(x,2,240,1024,82)-.5)*6:ust,pu=p=>Math.pow(1-kis(p/.5),2.1)*.78;
 for(let y=ust;y<y1;y++){const[p,z]=Zs(y),lz=Math.log(z);for(let x=0;x<L;x++){if(y<kn(x))continue;const e=(fs(x,z)-.5)*.17+(fi(x,z)-.5)*.05,a=fa(x,z)-kul+e,b=fb(x,z),yy=fy(x,z)-yan+e*.55,r=fr(x,z);let c,k;
  if(yy>0){k=2;c=Y[kis(Math.floor((.5+(b-.5)*1.1)*3+(by(x,y)-.5)*.2),0,2)]}
  else if(a>0){k=1;let v=.42+(b-.5)*.8+kis(a*5)*.34;const q=mod(-lz*12+(r-.5)*3.6+(b-.5)*5,1),va=r>.5&&a>.03;// rüzgâr izi: ince, kopuk, yatay
    let i=kis(Math.floor(v*3+(by(x,y)-.5)*.18),0,2);if(va&&p>.05){if(q<.07)i=Math.max(0,i-1);else if(q<.12)i=3}c=i==3?KU:K[i]}
  else{k=0;c=S[kis(Math.floor((.52+(b-.5)*1.0)*3+(by(x,y)-.5)*.2),0,2)]}
  C[(y-ust)*L+x]=k;A[(y-ust)*L+x]=a;t.koy(x,y-ust,c);const h=pu(p);if(h>.02)t.kars(x,y-ust,ps,h,9);if(kenar&&y-kn(x)<1.6)t.kar(x,y-ust,R('#f3e3a6'),.35)}}
 // saplar: uzaktan yakına. Yamanın kenarında gür, içinde tek tük ve kendi tonunda
 const r=rng(tohum+5),yk={koy(x,y,c){if(y<0)return;if(yk.h>.02)c=karis(c,ps,Math.floor(yk.h*9+by(x|0,y|0))/9);t.koy(x,y,c);if(yk.m){const i=t.ix(x,y);if(i<0||!yer0[i+3])return;const z=yer0;for(let q=0;q<3;q++)t.d[i+q]=c[q]+(z[i+q]-c[q])*yk.m}}},yer0=t.d.slice(),sakin=p=>.56+.16*kis(p/.35);
 const sap=(x,y,h,n,m,uc)=>{for(let i=0;i<n;i++){const X=x+r(-.55,.55)*h,hh=h*r(.45,1),g=r(.15,.75),c=m[r(0,m.length)|0],w=h>9?2:1;for(let k=0;k<hh;k++){const q=k/hh;for(let j=0;j<(q>.6?1:w);j++)yk.koy(X+j+g*k*q,y-k,uc&&q>.62?uc:c)}}};
 for(let y=4;y<H;){const[p]=Zs(y+ust),h=2+p*17;yk.h=pu(p);yk.m=sakin(p);for(let x=r(0,h);x<L;x+=h*r(.35,1.0)){const k=sn(x,y),av=k==9?0:A[(y|0)*L+mod(x|0,L)];
   if(k==0){const us=sn(x,y-h*.6)!=0,al=sn(x,y+Math.max(1,h*.3))!=0;yk.m=sakin(p)+(us||al?-.12:.14);if(us||al){sap(x,y+(al?h*.2:0),h*r(.7,1.25),p>.15?6:3,mp,r()<.6?UC:0);if(al)sap(x,y+h*.2,h*.4,3,[DIP,mp[0]],0)}else if(r()<.16)sap(x,y,h*r(.5,.8),4,mp.slice(0,2),r()<.5?mp[2]:0)}
   else if(k==1){yk.m=sakin(p)-.04;const yo=.42*Math.exp(-av/.022);if(r()<yo*.8+.010)sap(x,y,h*r(.5,1),r()<.5?5:3,mp,UC);else if(r()<.03){const w=r(1,2+p*4);for(let i=0;i<w;i++)yk.koy(x+i,y,KG)}}}
  y+=1.2+p*6}
 // anız: yanmış tarlanın sıraları. Sıralar kopuk, sap dipleri kısa ve kısık
 for(let lz=0;lz<3.2;lz+=.05){const z=Math.exp(lz),p=(1/z-.06)/.94,y=UF+p*(YK-UF)-ust;if(p<.03||y<2||y>=H)continue;const h=1+p*7;yk.h=pu(p);yk.m=.62;for(let x=r(0,4);x<L;x+=h*r(.35,1.5)){const u=x/Math.pow(p+.1,.5),e=(N(x,7,300,1024,83)-.5)*h*2.4+r(-.5,.5)*h*.55,Y0=y+e;if(sn(x,Y0)!=2||N(x,(lz*300)|0,90,8,87)<.42)continue;const hh=h*r(.25,1),c=r()<.10?mp[0]:AN[r()<.35?0:1],eg=r(-.3,.6);for(let k=0;k<hh;k++)yk.koy(x+k*eg,Y0-k,c);if(p>.4)yk.koy(x+1,Y0,c)}}
 t.yaz(ad+'.png')}
const is={uzak:()=>ova({ad:'plain_far',L:2880,ust:604,y1:712,tohum:4,kul:.53,yan:.64}),orta:()=>{ova({ad:'plain_mid',L:3840,ust:640,y1:1006,tohum:31,kul:.50,kenar:1,yan:.655});
  // seyrek ot: rüzgârla eğilen ayrı kat ve boy haritası
  const L=3840,H=366,ot=new Tuval(L,H,L),boy=new Tuval(L,H,L),r=rng(9),m=PL.saman.slice(1).map(R);const kay={koy(x,y,c){ot.koy(x,y,c);const i=boy.ix(x,y);if(i>=0){const q=kis((kay.y-y)*8,0,255);boy.d[i]=boy.d[i+1]=boy.d[i+2]=q;boy.d[i+3]=255}}};
  const G=[];for(let k=0;k<26;k++)G.push([r(0,L),30+Math.pow(r(),1.3)*320]);G.sort((a,b)=>a[1]-b[1]);for(const[cx,cy]of G){const h=4+cy/366*17;for(let k=0;k<46;k++){const u=r(-1,1),x=cx+u*h*6,y=cy+r(-1,1)*h*.45,hh=h*r(.45,1)*(1-.6*u*u),g=r(.2,.7),c=m[r(0,m.length)|0];kay.y=y;for(let q=0;q<hh;q++)kay.koy(x+g*q*q/hh,y-q,q>hh*.65&&k%3==0?R('#e2c878'):c)}}
  for(let i=0;i<boy.d.length;i+=4)boy.d[i+3]=255;ot.yaz('plain_grass.png');boy.yaz('plain_grass_height.png');new Tuval(1700,250).yaz('plain_light.png')},
 // ufukta ince dumanlar: sönmeyen yangın. Dipte ince, yukarıda rüzgârla sağa yatar ve dağılır
 duman(){const L=2880,H=440,dip=H-10,t=new Tuval(L,H,L);for(const[x0,boy,s,g]of[[430,360,3,1],[1180,250,7,.8],[1235,190,9,.6],[2210,330,5,.9]]){for(let k=0;k<boy;k++){const q=k/boy,cx=x0+Math.pow(q,1.7)*boy*.42+Math.sin(k/34+s)*(3+q*13)+(noise(k/22,s,3)-.5)*(4+q*22),w=2.5+q*17*(.7+.6*noise(k/30,s+4,5));for(let i=-w;i<=w;i++){const u=i/w,a=(1-u*u)*(1-Math.pow(q,1.4))*.62*g*(.55+.9*noise((cx+i)/13,k/19,s+9));t.orts(cx+i,dip-k,R(u<-.25?'#c3c4b8':u<.35?'#98a3a4':'#7f9197'),a,6)}}}t.yaz('duman.png')},
 // puslu oba: ufkun hemen önünde çökmüş çadırlar, kağnı, sönmüş ocaklar, balballar; açıklık farkı az
 oba(){const L=3840,H=300,dip=250,t=new Tuval(L,H,L),B=require('./oba.js'),pal=(q)=>{const g=mlz(['#4b7a78','#667f73','#828e78','#9ca183'],['#b0b48c','#c9c597','#e0d6a4'],'#f6ecc0');const P={};for(const k in M)P[M[k]]=g;P[M.IS]=mlz(['#2f6d78','#3b7a82'],['#5b9493','#7faca0'],'#c4d8b4');return puslaM(P,PL.pus,q)};
  const ko=(Hn,x,y,q,c)=>{const b=boya(Hn,{L:PL.ISIK,mlz:pal(q),rim:1,rimEsik:5,yuz:1,gur:.3,dg:.5,ort:.42,golge:70,dolgu:[-.4,.5,.6]});for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++)if(j-b.oy>3)b.d[(j*b.w+i)*4+3]=0;t.res(b,x,y,c)};
  const ps=R('#d9d3b4'),K=PL.kul.map(R);
  ko(B.cadir(.46,{tur:'yatik',s:3}),300,dip-26,.46);ko(B.kagni(.42),880,dip-20,.46,1);ko(B.cadir(.44,{tur:'yatik',s:11,kece:.34,egim:.16}),1260,dip-24,.44);ko(B.balbal(.42,{eg:.1}),3010,dip-34,.52);ko(B.balbal(.36,{eg:-.16,s:7}),3064,dip-36,.54);ko(B.cadir(.34,{tur:'iskelet',s:5}),1500,dip-34,.54);ko(B.cadir(.40,{tur:'yatik',s:8,yon:-1}),2180,dip-26,.47);ko(B.cadir(.34,{tur:'yatik',s:14,kece:.3,yon:-1}),2480,dip-30,.52);ko(B.kagni(.36),2700,dip-28,.52);ko(B.balbal(.44,{eg:-.08,s:6}),3300,dip-30,.5);ko(B.cadir(.3,{tur:'iskelet',s:9}),3560,dip-36,.56);
  // dipleri küle gömülür
  for(let x=0;x<L;x++){for(let y=dip-60;y<H;y++){const q=kis((y-(dip-58))/62);if(t.d[(y*L+x)*4+3])t.kars(x,y,ps,q*q*.8,8)}}
  t.yaz('camp.png')}};
for(const k of process.argv.slice(2).length?process.argv.slice(2):Object.keys(is)){const z=Date.now();is[k]();console.log(k,Date.now()-z,'ms')}
