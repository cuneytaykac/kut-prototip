// A. Bulut cephesi: gökteki kümelerin yere inmiş hâli; her küme kendi ekseninde ağır ağır öne devrilir
const{O,W,H,FX,GR,N,nt,top,boya}=require('./govde.js'),{rng,kis,sm}=O;const T=4.8,PI2=Math.PI*2;
// küme: cepheye göre x, yerden yükseklik, yarıçap, öne çıkış, devrilme (derece/döngü)
const KUME=[[-60,120,150,150,95],[-175,330,185,110,80],[-20,585,235,190,70],[-150,860,250,130,66],[-330,140,190,60,70],[-440,420,230,50,60],[-330,700,240,70,56],[-500,900,270,40,50],[-640,180,230,20,55],[-740,520,270,15,46],[-660,800,270,20,44],[-960,240,280,8,40],[-1060,600,300,8,36],[-980,920,300,8,36]];
const PF=KUME.map(([X,h,r,z,d],i)=>{const q=rng(11+i*7),P=[];const n=i<4?26:i<8?18:13;for(let k=0;k<n;k++){const c=[];for(let j=0;j<9;j++)c.push([-2.6+j/8*3.4+q(-.2,.2),q(.70,1.0),q(.22,.42)]);P.push({a:k/n*PI2+q(-.2,.2),p0:(k*.618)%1,u:Math.sqrt(q(.06,1)),r:q(.28,.46),z:q(-.10,+(process.env.PZ||.24)),c,k:q(900)})}return{P,X,h,r,z,d:d*Math.PI/180}});
function A(t){const Z=new Float32Array(N),tt=t/T;for(const L of PF){const cx=FX+L.X,cy=GR-L.h,nf=1+.035*Math.sin(tt*PI2+L.X);top(Z,cx,cy,L.r*.88*nf,L.z,L.h,.5,.16);
  for(const q of L.P){const p=(q.p0+tt)%1,e=sm(kis(p/.32))*(1-sm(kis((p-.72)/.28)));if(e<.06)continue;const a=q.a+(p-.5)*L.d*1.3,ro=L.r*(q.u*.80+.20*sm(p))*.86,r=L.r*q.r*(.35+.65*e),x=cx+Math.cos(a)*ro,y=cy+Math.sin(a)*ro,ic=Math.sqrt(Math.max(0,1-(ro/L.r)**2)),z=L.z+ic*L.r*.46+q.z*L.r-(1-e)*L.r*.42;
   top(Z,x,y,r,z,q.k,.95,.12);if(r>15)for(const[b,m,s]of q.c)top(Z,x+Math.cos(b)*r*m*.92,y+Math.sin(b)*r*m*.92,r*s*(.4+.6*e),z+r*.34,q.k+b*9,1,.10)}}
 // dip: zemine oturur
 for(let y=GR+4;y<H;y++)Z.fill(0,y*W,y*W+W);
 return boya(Z,{a:+(process.env.PA||.42),b:+(process.env.PB||.34),taban:+(process.env.PT||.42),ek:(x,y)=>{const d=FX-x,h=GR-y;return .13*(1-kis((d+80)/420))-.12*kis((d-220)/420)+.30*(1-kis((h-50)/170))*(1-kis((d-200)/900)*.35)-.05*kis((h-500)/400)}})}
module.exports={ciz:A,T,ad:'A',kare:10};
if(require.main===module){const{KLP}=require('./govde.js'),F=new O.Tuval(W,H),s=A(+process.argv[3]||0);for(let i=0;i<N;i++){const c=s[i]?KLP[s[i]-1]:[150,150,130];F.d[i*4]=c[0];F.d[i*4+1]=c[1];F.d[i*4+2]=c[2];F.d[i*4+3]=255}O.pngYaz(process.argv[2],W,H,F.d)}
