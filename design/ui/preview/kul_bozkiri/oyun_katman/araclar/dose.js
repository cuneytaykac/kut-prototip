// Zemin takımının dizilişi: OKU.md'deki kuralın çalışan hâli. harita: satır dizisi ('#' dolu, '.' boş, 'x' dipsiz çukur, 'd' kuru dere boşluğu)
const O=require('./ortak.js'),{mod,CIK,R}=O,fs=require('fs'),path=require('path'),C=64,PX=2048,SK=PX/C;const oku=ad=>{const p=O.pngOku(path.join(CIK,ad));return p};
let kit=null;const yukle=()=>kit||(kit=(()=>{const J=JSON.parse(fs.readFileSync(path.join(CIK,'olculer.json'))).zemin;return{J,acik:oku(J.acik),koyu:oku(J.koyu),arka:oku(J.arka)}})());
const tablo=(t,q)=>{q=Math.max(0,Math.min(t.length-1,q));const i=Math.floor(q);return i+1<t.length?t[i]+(t[i+1]-t[i])*(q-i):t[i]};
// t: Tuval, ana: odanın asıl zemin satırı, catlak: sütun aralıkları (kuru dere tabanı)
function dose(t,har,ana,{catlak=[],arka=true,on=true}={}){const{J,acik,koyu,arka:ar}=yukle(),P=J.parca,K=J.kayma,nh=har.length,nw=har[0].length;const at=(c,r)=>r<0?'.':har[Math.min(r,nh-1)][Math.max(0,Math.min(nw-1,c))],dolu=(c,r)=>at(c,r)=='#';
 // koyuluk: zeminin üstündeki yar gün görür, altı toprağın koyusuna geçer (satır köşelerinde değer, arası düz geçiş)
 const kk=[0,0,.2,.75,1],koy=Y=>tablo(kk,Y/C-ana+3);// ana-3..ana+1
 const ust=(c,r)=>{let q=r;while(q>0&&dolu(c,q-1))q--;return q};const kd=[1,1,.90,.80,.72,.66,.62],DIP=[8,19,34];const kose=(c,r)=>{if(r<=ana)return 1;let m=99;for(const x of[c-1,c])for(const y of[r-1,r])m=Math.min(m,dolu(x,y)?r-ust(x,y):0);return tablo(kd,m)};
 const bas=(pr,sx,w,X,Y,{kl=0,kt=0,kr=0,kb=0,uste=0,hc,hr}={})=>{const[px,py,pw,ph]=P[pr];const fx=(Y,X)=>{if(hc==null)return 1;const u=Math.max(0,Math.min(1,(X-hc*C)/C)),v=Math.max(0,Math.min(1,(Y-hr*C)/C));const a=G[0]+(G[1]-G[0])*u,b=G[2]+(G[3]-G[2])*u;return a+(b-a)*v};const G=hc==null?null:[kose(hc,hr),kose(hc+1,hr),kose(hc,hr+1),kose(hc+1,hr+1)];const h=hc!=null&&uste==0&&pr=='dolgu'?C:ph;const oy=pr=='dolgu'||pr=='sol'||pr=='sag'?mod(hr,4)*C:0,hh=pr=='sol'||pr=='sag'?C:h;
  for(let y=kt;y<hh-kb;y++){const dy=Y+y,k=uste?0:koy(dy);for(let x=kl;x<w-kr;x++){const i=((py+oy+y)*PX+px+sx+x)*4,a=acik.d[i+3]/255;if(!a)continue;const f=fx(dy,X+x),c=[0,1,2].map(q=>(acik.d[i+q]*(1-k)+koyu.d[i+q]*k)*f+DIP[q]*(1-f));t.ort(X+x,dy,c,a)}}};
 if(arka)for(let r=ana;r<nh;r++)for(let c=0;c<nw;c++){const q=at(c,r);if(q!='x'&&q!='d')continue;const[px,py]=J.arka_parca.duvar,f=q=='x'?[.20,.07,.03,.02]:[1],kc=R(q=='x'?'#050b16':'#33454e');/* duvarın altına 16 piksel girer: yarın girintisinde ova görünmez */const e0=dolu(c-1,r)?-16:0,e1=dolu(c+1,r)?16:0;for(let y=0;y<C;y++)for(let x=e0;x<C+e1;x++){if(y<9&&(x<0&&!dolu(c-1,r-1)||x>=C&&!dolu(c+1,r-1)))continue;const i=((py+mod((r-ana)*C+y+J.arka_ust_satir,256))*PX+px+mod(mod(c,SK)*C+x,PX))*4,g=tablo(f,r-ana+y/C);t.koy(c*C+x,r*C+y,[0,1,2].map(k=>kc[k]+(ar.d[i+k]-kc[k])*g))}}
 if(arka)for(let c=0;c<nw;c++)if('xd'.includes(at(c,ana))){const[px,py,,ph]=J.arka_parca.dudak;const s=at(c,ana)=='x'?.52:1;for(let y=0;y<ph;y++)for(let x=0;x<C;x++){const i=((py+y)*PX+px+mod(c,SK)*C+x)*4;t.ort(c*C+x,ana*C+K.arka_dudak[1]+y,[ar.d[i]*s,ar.d[i+1]*s+4*(1-s),ar.d[i+2]*s+14*(1-s)],ar.d[i+3]/255)}}
 if(!on)return;const her=f=>{for(let r=0;r<nh;r++)for(let c=0;c<nw;c++)if(dolu(c,r))f(c,r,!dolu(c-1,r),!dolu(c+1,r),!dolu(c,r-1),!dolu(c,r+1))};
 // 1 dolgu: açık kenarlardan içeri çekilir, düz hücre kenarı görünmez
 her((c,r,so,sa,us,al)=>bas('dolgu',mod(c,SK)*C,C,c*C,r*C,{kl:so?14:0,kr:sa?14:0,kt:us?8:0,kb:al?16:0,hc:c,hr:r}));
 // 2 yanlar, 3 alt
 her((c,r,so,sa,us,al)=>{if(so)bas('sol',0,56,c*C+K.sol[0],r*C,{kt:us?8:0,kb:al?16:0,hc:c,hr:r});if(sa)bas('sag',0,56,c*C+C+K.sag[0],r*C,{kt:us?8:0,kb:al?16:0,hc:c,hr:r});if(al)bas('alt',mod(c,SK)*C,C,c*C,r*C+C+K.alt[1],{kl:so?6:0,kr:sa?6:0,hc:c,hr:r})});
 // 4 üst örtü ve uçtaki dudak, 5 yar dibine yığılan kül
 her((c,r,so,sa,us)=>{if(!us)return;const ck=catlak.some(([a,b])=>c>=a&&c<=b);bas(ck?'ust_catlak':'ust',mod(c,SK)*C,C,c*C,r*C,{uste:1});if(ck)return;const v=1+mod(c*5+r*3,3);if(so)bas('dudak_sol_'+v,0,34,c*C+K.dudak_sol[0],r*C,{uste:1});if(sa)bas('dudak_sag_'+v,0,34,c*C+C+K.dudak_sag[0],r*C,{uste:1})});
 her((c,r,so,sa,us)=>{if(!us)return;const v=1+mod(c+r,2);if(dolu(c-1,r-1))bas('kose_sol_'+v,0,84,c*C+K.kose_sol[0],r*C+K.kose_sol[1],{uste:1});if(dolu(c+1,r-1))bas('kose_sag_'+v,0,84,c*C+C+K.kose_sag[0],r*C+K.kose_sag[1],{uste:1})})}
module.exports={dose,C};
