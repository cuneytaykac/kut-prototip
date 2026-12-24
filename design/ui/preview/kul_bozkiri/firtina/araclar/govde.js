// Fırtına gövdesi: yükseklik haritası + güneşten gelen ışık -> 5 basamaklı ton. Bulutlarla aynı el (sert kenar, dizili nokta geçişi, altın kenar).
// Yerel ölçü: FX sütunu cephenin yerdeki çizgisi, GR satırı zemin. Sol yan için çizilir; sağ yan aynadır (güneş hep ortada kalır).
const O=require('../../oyun_katman/araclar/ortak.js'),{noise,fbm,rng,kis,sm,by,karis,R,mod,hash}=O;
const W=1560,H=1010,FX=1200,GR=985,N=W*H;
// 0..14 ton + 15 kenar ışığı. Koyu uç bulutun koyusuyla aynı, orta tonlar külün sıcak grisi
const KLP=['#2f4356','#38505f','#445c69','#526971','#617577','#728079','#848a79','#969479','#a89d78','#b9a677','#c8b078','#d4ba7e','#dec588','#e6cf96','#ecd9a4','#f7e8b8'].map(R);
const G=1<<9,NT=(()=>{const a=new Float32Array(G*G);const{pnoise}=O;for(let y=0;y<G;y++)for(let x=0;x<G;x++)a[y*G+x]=pnoise(x/16,y/16,7,32,32)*.62+pnoise(x/7.11,y/7.11,9,72,72)*.38;return a})(),nt=(x,y)=>NT[((y|0)&511)*G+((x|0)&511)];
const yum=(A,q,w=W,h=H)=>{const B=new Float32Array(A.length),C=new Float32Array(A.length),k=1/(2*q+1);for(let y=0;y<h;y++){let a=0;const o=y*w;for(let x=-q;x<w;x++){if(x+q<w)a+=A[o+x+q];if(x-q-1>=0)a-=A[o+x-q-1];if(x>=0)B[o+x]=a*k}}for(let x=0;x<w;x++){let a=0;for(let y=-q;y<h;y++){if(y+q<h)a+=B[(y+q)*w+x];if(y-q-1>=0)a-=B[(y-q-1)*w+x];if(y>=0)C[y*w+x]=a*k}}return C};
// top: yarı küre, kenarı tablo gürültüsüyle bozulur
const top=(Z,px,py,r,z,k,bas=.75,puruz=.22)=>{const x0=Math.max(0,px-r*1.1|0),x1=Math.min(W-1,px+r*1.1|0),y0=Math.max(0,py-r*1.1|0),y1=Math.min(H-1,py+r*1.1|0),ks=40/r,kx=k*37,ky=k*91;for(let y=y0;y<=y1;y++){const dy=(y-py)/r;for(let x=x0;x<=x1;x++){const dx=(x-px)/r;let d=dx*dx+dy*dy;if(d>1.2)continue;d*=1+puruz*(nt((x-px)*ks+kx,(y-py)*ks+ky)-.35)*2;if(d>=1)continue;const v=z+r*bas*Math.sqrt(1-d),i=y*W+x;if(v>Z[i])Z[i]=v}}};
// yükseklikten tona. ek(x,y,i): yerel açıklık payı; is: ışık yönü
function boya(Z,{is=[.80,-.44,.42],a=.34,b=.40,taban=.40,n=6,dw=.5,ek=null,r2=34,keskin=16,kenar=1}={}){const[lx,ly,lz]=is,z1=yum(Z,2),zo=yum(yum(Z,12),12),z2=yum(yum(Z,r2),r2),o=new Uint8Array(N);
 for(let y=1;y<H-1;y++)for(let x=1;x<W-1;x++){const i=y*W+x;if(Z[i]<=0)continue;const g=(A,q)=>[(A[i+(x+q<W?q:0)]-A[i-(x-q>=0?q:0)])/(2*q),(A[y+q<H?i+q*W:i]-A[y-q>=0?i-q*W:i])/(2*q)];
  const[p,q]=g(z1,2),[c,d]=g(z2,6),l1=Math.sqrt(1+p*p+q*q),l2=Math.sqrt(.5+c*c+d*d);const n1=(-p*lx-q*ly+lz)/l1,n2=(-c*lx-d*ly)/l2,oy=kis((zo[i]-Z[i])/26);
  let v=taban+(n1-.34)*a+n2*b-oy*.20+(ek?ek(x,y,i):0);const w=v*n+(by(x,y)*.55+nt(x*3.1,y*3.9)*.45-.5)*dw;o[i]=1+Math.round(kis(Math.floor(w),0,n-1)*14/(n-1))}
 if(kenar){const s=o.slice(),X2=Math.round(lx*3),Y2=Math.round(ly*3),X5=Math.round(lx*7),Y5=Math.round(ly*7);for(let y=8;y<H-8;y++)for(let x=8;x<W-8;x++){const i=y*W+x,c=s[i];if(!c)continue;const j=i+Y2*W+X2,k=i+Y5*W+X5;
  if(!s[j]){o[i]=16;continue}// göğe bakan kenar
  if(!s[k]){o[i]=Math.min(15,c+4);continue}
  const f=Z[i]-Z[j];if(f>keskin&&c>5)o[i]=c>9?16:Math.min(15,c+4);else if(Z[i]-Z[k]>keskin*1.6&&c>5)o[i]=Math.min(15,c+2)}}
 return o}
module.exports={O,W,H,FX,GR,N,KLP,nt,yum,top,boya};
