// node gok.js [gok gunes bulut dag tepe] : arka planın uzak katları
const O=require('./ortak.js'),{noise,fbm,rng,kis,sm,karis,R,by,mal,mlz,boya,MZ:M,Tuval,karo,mod,hash}=O,PL=require('./palet.js');
class Bk extends Tuval{kar(x,y,c,a){this.ort(x,y,c,a)}kars(x,y,c,a,n){this.orts(x,y,c,a,n)}}
const UFUK=828;// gök resminde ufuk satırı
const isler={
gok(){const W=1920,H=1304,t=new Tuval(W,H),n=44,L=[],d=PL.gok;for(let i=0;i<n;i++){const q=i/(n-1)*UFUK;let k=0;while(k<d.length-2&&q>d[k+1][0])k++;L.push(karis(d[k][1],d[k+1][1],kis((q-d[k][0])/(d[k+1][0]-d[k][0]))))}
 // dağdan yelpaze gibi açılan yüksek, ince buz bulutları: göz dağa gider
 const cx=1040,cy=UFUK+40,ac=R('#fbf6d8'),ps=R(PL.pus);
 for(let y=0;y<H;y++)for(let x=0;x<W;x++){if(y>UFUK+50){t.koy(x,y,ps);continue}
  const yy=y+(fbm(x/700,y/190,3,3)-.5)*70*(1-.6*y/UFUK);const i=kis(Math.floor(yy/UFUK*(n-1)+by(x,y)*.95),0,n-1);t.koy(x,y,L[i]);
  const dx=(x-cx)*.8,dy=cy-y;if(dy<60)continue;const r=Math.hypot(dx,dy),a=Math.atan2(dx,dy);const b=fbm(a*2.1+3,Math.log(r)*1.1,11,2),s=fbm(a*9+b*2.2,Math.log(r)*1.5+4,17,3),u=fbm(a*34+b*3,Math.log(r)*2.6,23,2);
  let v=(b-.47)*2.6*(.35+1.25*(s-.32))*(.72+.55*u);v*=sm(kis((r-330)/260))*(1-.35*kis((r-900)/500));v=kis(v,0,.6)*sm(kis(v/.22));if(v>.015)t.kars(x,y,ac,v,16)}
 t.yaz('sky.png')},
gunes(){const W=1500,H=1000,t=new Tuval(W,H),cx=750,cy=500,h=R(PL.hale),k=R(PL.gunes),HR=286;
 for(let y=0;y<H;y++)for(let x=0;x<W;x++){const dx=x-cx,dy=y-cy,d=Math.hypot(dx,dy),a=Math.atan2(dy,dx);let v=.78*Math.exp(-d/150)*sm(kis((640-d)/420));if(v>.001)t.orts(x,y,h,v,22);
  // halka: her yerinde aynı, ince ve sönük
  const w=d<HR?6:14,q=1-Math.abs(d-HR)/w;if(q>0)t.orts(x,y,k,q*.30,9)}
 const r=58;for(let j=-r-3;j<=r+3;j++)for(let i=-r-3;i<=r+3;i++){const d=Math.hypot(i,j);if(d<r)t.koy(cx+i,cy+j,R(d>r-4?'#fff3b4':'#fffdf0'));else if(d<r+3)t.ort(cx+i,cy+j,k,.7)}
 t.yaz('sun.png')},
bulut(){const m=mal(PL.bulut,PL.bulutKenar);// ışık soldan ve yukarıdan
 {const L=2880,H=640,t=new Bk(L,H,L),dip=H-30,b=(x,w,h,s,n,mm=m,erit=.34)=>O.bulut(t,{x,y:dip,w,h,s,m:mm,gx:x-900,gy:-500,n,erit,kb:[.10,.24]});const uz=O.pusla(m,PL.pus,.34);
  b(560,1500,150,57,120,uz,.5);b(2050,1700,170,63,130,uz,.5);b(1500,900,120,65,90,uz,.5);
  b(1500,900,330,41,150);b(260,760,190,47,110);b(2360,980,280,59,150);
  t.yaz('clouds_low.png')}
 {const L=3840,H=460,t=new Bk(L,H,L);for(const[x,y,w,h,s,n]of[[1240,214,560,120,43,80],[2300,330,900,170,49,110],[3260,190,520,100,83,70],[3560,350,360,60,87,50]])O.bulut(t,{x,y,w,h,s,m,gx:x-700,gy:-500,n,erit:.3,kb:[.1,.24]});t.yaz('clouds.png')}
 // kül perdesi bu hava için boş: gök temiz kalsın
 {const t=new Tuval(3840,690,3840);t.yaz('ash_curtain.png')}},
dag(){const{dag}=require('./dag.js'),s=350,W=1100,H=460,ox=530,oy=H-14,ps=R(PL.pus),mz=(p,q)=>({[M.DEMIR]:mlz(p.g,p.i,p.k,p.c),[M.SUS]:mlz(q.g,q.i,q.k),[M.IS]:mlz(p.g.map(c=>karis(c,q.g[1],.35)),p.i.map(c=>karis(c,q.i[1],.3)),q.k)});
 const ciz=yanik=>{const m=dag(s),b=boya(m,{L:[-.66,.52,.34],mlz:mz(PL.dag,yanik?PL.dagIc:{g:PL.dag.g.slice(1,4),i:PL.dag.i.slice(0,3),k:PL.dag.i[2]}),rim:2,rimEsik:s*.04,gur:.3,golge:150,ort:.36,dg:.6,dolgu:[-.5,.45,.5],yuz:1,isik:.74,esik:.16,lamba:yanik?[{x:m.ic.orta[0],y:m.ic.orta[1],z:.12*s,r:.2*s,g:.9},{x:m.ic.ust[0],y:m.ic.ust[1],z:.1*s,r:.16*s,g:.95}]:[],aoR:[3,s*.03,s*.07]});
  const t=new Tuval(W,H);t.res(b,ox,oy+6);for(let y=0;y<H;y++)for(let x=0;x<W;x++)t.kars(x,y,ps,Math.pow(kis((y-(oy-s*.62))/(s*.62)),1.4)*.72+.10,9);return t};
 const ya=ciz(1),so=ciz(0);so.yaz('mountain.png');const f=new Tuval(W,H);for(let i=0;i<f.d.length;i+=4)if(ya.d[i+3]&&(ya.d[i]!=so.d[i]||ya.d[i+1]!=so.d[i+1]||ya.d[i+2]!=so.d[i+2]))for(let k=0;k<4;k++)f.d[i+k]=ya.d[i+k];f.yaz('mountain_light.png');new Tuval(W,H).yaz('mountain_dim.png');
 const g=new Tuval(560,520),c=R('#fffbe0');for(let y=0;y<520;y++)for(let x=0;x<560;x++){const a=Math.hypot((x-280)/(s*.42),(y-300)/(s*.72));if(a<2)g.orts(x,y,c,.7*Math.exp(-a*1.9)*(1-a/2),12)}g.yaz('mountain_glow.png')},
tepe(){const L=2880,H=130,dip=H-14,t=new Tuval(L,H,L),{N,F}=karo(L,512),ps=R(PL.pus);const kg=(c,r,h,x)=>{let q=mod(x-c+L/2,L)-L/2;q/=r;return Math.abs(q)>=1?0:h*Math.pow(Math.cos(q*1.5708),2)},dal=(x,a,p1,g1,p2,g2)=>(N(x,a,p1,512,a)-.5)*g1+(N(x,a,p2,512,a+7)-.5)*g2;
 const sira=(f,m,pg,s,dp)=>{m=m.map(R);const n=m.length;for(let x=0;x<L;x++){const h=f(x);if(h<=0)continue;const e=(f(x+8)-f(x-8))/16,y0=Math.ceil(dp-h);for(let y=y0;y<dp+6;y++){const d=y-y0;t.koy(x,y,m[kis(Math.floor((.5+e*2.6+(F(x,y+x*1024/L,190,30,s,2)-.5)*.35)*n+(by(x,y)-.5)*.5),0,n-1)]);if(d<2)t.kar(x,y,R('#fdf6cf'),e>-.02?.6:.15);t.kars(x,y,ps,kis(d/(h*.9+20))*pg,8)}}};
 sira(x=>16+dal(x,3,520,18,150,5)+kg(760,470,52,x)+kg(1980,520,58,x)+kg(2660,330,30,x),PL.tepe1,.85,2,dip-4);
 sira(x=>8+dal(x,5,380,10,110,4)+kg(250,330,60,x)+kg(560,200,34,x)+kg(1480,300,50,x)+kg(2300,360,56,x),PL.tepe2,.8,4,dip);t.yaz('hills.png')},
kus(){const W=520,H=260,t=new Tuval(W,H),r=rng(12),c=R('#1f5f6d');for(let k=0;k<26;k++){const a=r(0,6.28),d=Math.pow(r(),.6),x=W/2+Math.cos(a)*d*220,y=H/2+Math.sin(a)*d*95-(x-W/2)*.12,s=r(3,8),e=r(.2,.9);for(let i=-s;i<=s;i++){const q=Math.abs(i)/s,yy=y-Math.sin(q*2.2)*s*e*.7+q*q*s*.4;t.ort(x+i,yy,c,.85);if(q<.55)t.ort(x+i,yy+1,c,.7)}}t.yaz('birds.png')}};
const is=process.argv.slice(2).filter(q=>isler[q]);for(const k of is.length?is:Object.keys(isler)){const z=Date.now();isler[k]();console.log(k,Date.now()-z,'ms')}
