// Tek ışık, tek malzeme: zemin, eşya, sıçrama taşı ve heykel hepsi buradan boyanır. Güneş arkada: ön yüz gölgede, üstler ve kenarlar altın.
const O=require('./h/ortak.js'),{mlz,boya,MZ:M,puslaM,R,noise,hash,rng,kis,by,Tuval,karis}=O,PL=require('./renkler.js');
const mt=q=>mlz(q.g,q.i,q.k,q.c);
const MZL={[M.TAS]:mt(PL.kaya),[M.TOPRAK]:mt(PL.toprak),[M.KIRIK]:mt(PL.taze),[M.AHSAP]:mt(PL.ahsap),[M.KECE]:mt(PL.kece),[M.IP]:mt(PL.ip),[M.KUL]:mt(PL.kul),[M.IS]:mt(PL.komur),[M.DERI]:mt(PL.kemik),[M.DEMIR]:mt(PL.demir),[M.SUS]:mt(PL.al)};
const AY={L:PL.ISIK,mlz:MZL,rim:2,rimEsik:7,rimAz:.30,cizgi:0,yuz:1,gur:.34,dg:.52,ort:.47,dolgu:PL.DOLGU,golge:80,isik:1.0,esik:.20,ao:1};
// nesneyi boyar. pus: 0 yakın, 1 havaya karışmış
const nes=(H,o={})=>{const{pus=0,...e}=o;return boya(H,{...AY,...(pus?{mlz:puslaM(MZL,PL.pus,pus)}:{}),...e})};
// yere değen yer: kül ve toprak nesnenin dibine birikir; rüzgâr soldan, kuyruk sağa uzar
const birik=(t,x,y,sol,sag,h,s,{pus=0,m=PL.kul}={})=>{const P=c=>pus?karis(c,PL.pus,pus):R(c),c=[...m.g,...m.i].map(P),u=P(m.i[3]),n=c.length-2;for(let i=-sol;i<sag;i++){const q=i<0?-i/sol:i/sag,hh=h*(i<0?Math.pow(1-q*q,.9):Math.pow(1-q,1.35))*(.62+.62*noise((x+i)/26,s,4)+.18*noise((x+i)/7,s,5));if(hh<.8)continue;for(let j=-Math.round(3*(1-q));j<hh;j++){const d=hh-j,v=.80-d/(h+2)*.75-(i>0?q*.12:-.10*q)+(noise((x+i)/9,(y-j)/3,s+6)-.5)*.28;const k=hash((x+i)>>1,(y-j)>>1,s+9)<.016;t.koy(x+i,y-j,d<1.2&&noise((x+i)/14,s,8)>.35?u:k?P(PL.komur.g[2]):c[kis(Math.floor(v*n+(by(x+i,y-j)-.5)*.5),0,n)])}}};
// ince kül: yalnız yukarı bakan kenarda
const kulle=(b,kal=4,s=3,{pus=0}={})=>{const w=b.w,h=b.h,D0=b.d.slice(),c=[PL.kul.g[2],PL.kul.i[1],PL.kul.i[2]].map(q=>pus?karis(q,PL.pus,pus):R(q));for(let x=3;x<w-3;x++)for(let y=1;y<h-1;y++){const i=(y*w+x)*4;if(!D0[i+3]||D0[i-w*4+3])continue;const bul=X=>{for(let q=-5;q<=5;q++){const Y=y+q;if(Y>0&&Y<h&&D0[(Y*w+X)*4+3]&&!D0[((Y-1)*w+X)*4+3])return q}return 9};const eg=Math.abs(bul(x+3)-bul(x-3)),m=noise(x/13,y/40+s,s);if(eg>6||m<.34)continue;const k=kal*(1-eg/7)*(.4+1.1*(m-.3));for(let j=0;j<k;j++){const o=((y+j)*w+x)*4;if(!D0[o+3])break;const q=c[j<1?2:j<k*.6?1:0];for(let e=0;e<3;e++)b.d[o+e]=q[e]}}return b};
const altKes=(b,pay=2)=>{for(let j=Math.max(0,b.oy+pay|0);j<b.h;j++)for(let i=0;i<b.w;i++)b.d[(j*b.w+i)*4+3]=0;return b};
// kenarı en dar kutuya kırpar, ayak noktasını deftere yazar
const D_=__dirname+'/ayak.json',fs=require('fs');
const teslim=(t,ad,fx,fy,sabit=null)=>{let k=t.kutu();if(sabit)k=sabit;const o=t.kes(k[0],k[1],k[2]-k[0],k[3]-k[1]);o.yaz(ad+'.png');const j=fs.existsSync(D_)?JSON.parse(fs.readFileSync(D_)):{};j[ad]=[fx-k[0],fy-k[1]];fs.writeFileSync(D_,JSON.stringify(j,Object.keys(j).sort(),0));return[o.w,o.h]};
module.exports={...O,PL,MZL,AY,nes,birik,kulle,altKes,teslim,mt};
