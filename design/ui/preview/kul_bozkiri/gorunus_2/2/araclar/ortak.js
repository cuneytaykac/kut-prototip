require('os').setPriority(19);
// Oyun katmanlarının ortak takımı: yana (ve gerekince dikine) dönen gürültü, istenen boyda tuval, PNG yazma.
// Onaylı çizim takımı ../../araclar içinden yalnız okunur.
const path=require('path'),fs=require('fs'),A=__dirname+path.sep;
const Q=require(A+'hacim.js'),D=require(A+'doga.js'),{hash,kis,sm,by,R,karis}=Q;const mod=(a,n)=>((a%n)+n)%n;
const CIK=process.env.KUT_CIK||path.join(__dirname,'../takim');
// kafesi P x Qy hücrede bir başa dönen gürültü
const pnoise=(u,v,s,P,Qy=1e9)=>{const xi=Math.floor(u),yi=Math.floor(v),a=sm(u-xi),b=sm(v-yi),x0=mod(xi,P),x1=mod(xi+1,P),y0=mod(yi,Qy),y1=mod(yi+1,Qy);const p=hash(x0,y0,s),q=hash(x1,y0,s),r=hash(x0,y1,s),t=hash(x1,y1,s);return p+(q-p)*a+(r-p)*b+(p-q-r+t)*a*b};
// Px x Py piksellik karoda dönen gürültü; ölçü en yakın tam bölene yuvarlanır
const karo=(Px,Py)=>{const N=(x,y,sx,sy,s)=>{const p=Math.max(1,Math.round(Px/sx)),q=Math.max(1,Math.round(Py/sy));return pnoise(x*p/Px,y*q/Py,s,p,q)};const F=(x,y,sx,sy,s,o=4)=>{let a=.5,t=0,n=0;for(let i=0;i<o;i++){t+=a*N(x,y,sx/2**i,sy/2**i,s+i*17);n+=a;a*=.5}return t/n};return{N,F}};
// istenen boyda tuval; L verilirse x yana döner
class Tuval{constructor(w,h,L=0){this.w=w;this.h=h;this.L=L;this.d=new Uint8ClampedArray(w*h*4)}
 ix(x,y){x=Math.floor(x);y=Math.floor(y);if(this.L)x=mod(x,this.L);return x<0||y<0||x>=this.w||y>=this.h?-1:(y*this.w+x)*4}
 koy(x,y,c){const i=this.ix(x,y);if(i<0)return;const d=this.d;d[i]=c[0];d[i+1]=c[1];d[i+2]=c[2];d[i+3]=255}
 kar(x,y,c,a){const i=this.ix(x,y),d=this.d;if(i<0||a<=0||!d[i+3])return;for(let k=0;k<3;k++)d[i+k]+=(c[k]-d[i+k])*a}
 kars(x,y,c,a,n=5){const q=Math.floor(a*n+by(x,y));if(q>0)this.kar(x,y,c,q/n)}
 ort(x,y,c,a){const i=this.ix(x,y),d=this.d;if(i<0||a<=0)return;const b=d[i+3]/255,o=a+b*(1-a);for(let k=0;k<3;k++)d[i+k]=(c[k]*a+d[i+k]*b*(1-a))/o;d[i+3]=o*255}
 orts(x,y,c,a,n=5){const q=Math.floor(kis(a)*n+by(x,y));if(q>0)this.ort(x,y,c,q/n)}
 res(b,x,y,cevir){x=Math.round(x);y=Math.round(y);for(let j=0;j<b.h;j++)for(let i=0;i<b.w;i++){const q=(j*b.w+(cevir?b.w-1-i:i))*4;if(b.d[q+3])this.koy(x+(cevir?-(b.w-1-b.ox):-b.ox)+i,y-b.oy+j,[b.d[q],b.d[q+1],b.d[q+2]])}}
 // dolu kısmın kutusu
 kutu(){let a=1e9,b=1e9,c=-1,e=-1;for(let y=0;y<this.h;y++)for(let x=0;x<this.w;x++)if(this.d[(y*this.w+x)*4+3]){if(x<a)a=x;if(x>c)c=x;if(y<b)b=y;if(y>e)e=y}return[a,b,c+1,e+1]}
 kes(x,y,w,h){const t=new Tuval(w,h);for(let j=0;j<h;j++)for(let i=0;i<w;i++){const s=this.ix(x+i,y+j);if(s>=0&&(this.L||(x+i>=0&&x+i<this.w)))for(let k=0;k<4;k++)t.d[(j*w+i)*4+k]=this.d[s+k]}return t}
 yaz(ad){const y=path.join(CIK,ad);fs.mkdirSync(path.dirname(y),{recursive:true});for(let i=0;i<this.d.length;i+=4)if(!this.d[i+3])this.d[i]=this.d[i+1]=this.d[i+2]=0;Q.pngYaz(y,this.w,this.h,this.d);return this}}
// onaylı sahnenin ayarları: duraklar.js çizime başlarken yakalanır, çizim yarıda kesilir
function ayar(){const Du=require(A+'duraklar.js'),r={ufuk:[],perde:[]},b=Q.bulut,g=Q.gok;Q.bulut=(t,o)=>r.ufuk.push(o);Q.gok=(t,d,o)=>{r.gok=[d,o]};Du.tavanKanca=(t,S,L,m)=>{r.S=S;r.tavan=L;r.mt=m;throw r};try{Du.yap('h2','bozkir')}catch(e){if(e!==r)throw e}Q.bulut=b;Q.gok=g;Du.tavanKanca=null;r.Du=Du;return r}
// parçaların defteri: her betik kendi bölümünü yazar
const defter=(ad,v)=>{const f=path.join(CIK,'olculer.json'),j=fs.existsSync(f)?JSON.parse(fs.readFileSync(f)):{};j[ad]=v;fs.writeFileSync(f,JSON.stringify(j,null,1).replace(/\[\s+([-\d.,\s]+?)\s+\]/g,(m,a)=>'['+a.replace(/\s+/g,' ')+']'))};
module.exports={...Q,D,A,CIK,mod,pnoise,karo,Tuval,ayar,defter,UF:D.UF,GY:D.GY};
