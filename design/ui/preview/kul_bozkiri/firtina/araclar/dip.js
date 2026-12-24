// Zemini yalayan kül akıntısı ve savrulanlar: saman, bez parçası, kopan kül. Üç seçenekte ortak. Hepsi sert kenarlı, saydamlık yok.
const{O}=require('./govde.js'),{rng,kis,sm,noise,R,mod}=O,PI2=Math.PI*2;
const px=(F,x,y,c)=>{x|=0;y|=0;if(x<0||y<0||x>=F.w||y>=F.h)return;const i=(y*F.w+x)*4;F.d[i]=c[0];F.d[i+1]=c[1];F.d[i+2]=c[2]};
// sivri uçlu, hafif dalgalı şerit
const serit=(F,x0,y0,L,k,dal,faz,c,uc)=>{for(let i=0;i<L;i++){const q=i/L,e=k*Math.pow(Math.sin(Math.PI*Math.pow(q,1.5)),.8),y=y0+Math.sin(q*4.2+faz)*dal,a=Math.round(y-e/2),b=Math.round(y+e/2);for(let j=a;j<b;j++)px(F,x0+i,j,j==a&&uc&&e>3?uc:c)}};
const AK=(()=>{const q=rng(5),r=[];for(let i=0;i<88;i++)r.push({p:q(),h:Math.pow(q(),1.7)*62,L:q(120,430),k:q(4,13),v:q(1.0,1.9),f:q(PI2),t:q()});return r.sort((a,b)=>b.h-a.h)})();
const T3=['#a3977b','#bfac80','#d9c18a','#ecd9a2'].map(R),UC=R('#f6e6b4');
// on: cephenin ekrandaki yeri, gy: zemin satırı, guc 0..1, yon hep sağa
function akinti(F,on,gy,t,guc=1,{geri=820,ileri=330}={}){const Y=geri+ileri;for(const a of AK){const u=mod(a.p+t*a.v*1.15,1),x=on-geri+u*(Y+a.L)-a.L,ilr=(x+a.L-on)/ileri;if(ilr>1||a.t>guc)continue;const s=kis(1.08-Math.max(0,ilr))*kis(u*6)*guc,h=a.h*(ilr>0?(1-.72*ilr):1);if(s<.12)continue;serit(F,x|0,gy-5-h,a.L*(.5+.5*s)|0,a.k*s*(h<12?1.15:.9),2+h*.10,a.f+t*9,T3[h>40?0:h>22?1:h>8?2:3],h<22?UC:null)}}
// ---- savrulanlar: cephenin önüne atılır, kavis çizer
const SA=(()=>{const q=rng(23),r=[];for(let i=0;i<46;i++)r.push({p:q(),y:q(10,430)*(q()<.55?.4:1),v:q(260,620),L:q(9,23),w:q(6,17)*(q()<.5?-1:1),a:q(PI2),yy:q(-60,70),T:q(.8,1.5),d:q(-260,-10),c:q()<.6?0:1});return r})();
const BZ=(()=>{const q=rng(41),r=[];for(let i=0;i<5;i++)r.push({p:(i*.37+.1)%1,y:[250,120,390,70,520][i],v:q(300,470),s:[25,19,29,16,22][i],w:q(4,7),a:q(PI2),yy:q(-50,60),T:q(1.3,1.9),d:q(-200,-60)});return r})();
const cizgi=(F,x,y,a,L,c,g)=>{const dx=Math.cos(a),dy=Math.sin(a);for(let i=-L/2;i<L/2;i+=.5)for(let k=0;k<g;k++)px(F,x+dx*i+k*.6*-dy,y+dy*i+k*dx,c)};
const BR=[['#2e4459','#46617a','#6d879a','#93a7ae'],['#38404c','#5b5e63','#837e74','#aba084']].map(p=>p.map(R));
function bez(F,x,y,s,a,f,m){// dalgalanan yırtık dörtgen
 const c=Math.cos(a),n=Math.sin(a);for(let j=-s*.42;j<s*.42;j++)for(let i=-s;i<s;i++){const u=i/s,yr=(noise(j/3+f,3,9)-.5)*.7;if(u>.86+yr*.5||u<-.95-yr*.3)continue;const d=Math.sin(u*3.4+f*5)*s*.22,b=Math.cos(u*3.4+f*5)*.8+j/s*.7,X=x+i*c-(j+d)*n,Y=y+i*n+(j+d)*c,t=m[b>.55?3:b>.05?2:b>-.45?1:0];px(F,X,Y,t);px(F,X+.5,Y+.5,t)}}
function savrulan(F,on,gy,t,guc=1,arka=0){for(const a of SA){const u=mod(a.p+t/a.T,1);if(guc<1&&a.p>guc)continue;const x=on+a.d+u*a.v*a.T,y=gy-a.y-Math.sin(u*3)*a.yy;if(y>gy-3)continue;const g=u<.08||u>.93?1:2;cizgi(F,x,y,a.a+t*a.w,a.L*(u>.93?.6:1),R(a.c?'#e9cf86':'#b98f48'),g)}
 for(const a of BZ){const u=mod(a.p+t/a.T,1);if(guc<1&&a.p>guc)continue;const x=on+a.d+u*a.v*a.T,y=gy-a.y-Math.sin(u*3)*a.yy;bez(F,x,y,a.s*Math.min(1,u*8,(1-u)*8),a.a+Math.sin(t*a.w)*1.1+t*1.6,t*1.5+a.p*9,BR[0])}}
module.exports={akinti,savrulan,px,serit,cizgi,bez};
