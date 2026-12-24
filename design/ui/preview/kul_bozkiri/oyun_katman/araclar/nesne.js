// node nesne.js : bayrak, balbal, tekerlek, ot, çatlak taş, kök, kül yığını, çakıl, ön plan otu. Her parçanın yere değen noktası olculer.json'a yazılır.
const O=require('./ortak.js'),{noise,rng,kis,R,by,boya,Hacim,MZ:M,Tuval,D,A,defter,puslaM,hash,karis}=O;const S=O.ayar().S,N=require(A+'oba.js'),DF={};
const LN=[.45,.62,.10];// ışık bütün nesnelerde sağdan ve üstten; ters yan gerekirse resim çevrilir
const nes=(Hn,{pus=0,L=LN,ay={}}={})=>boya(Hn,{L,mlz:pus?puslaM(S.mz,S.pus,pus):S.mz,rim:2,yuz:1,gur:.35,dg:.55,ort:.38,golge:110,dolgu:S.dolgu,...ay});
// tuvale kurar, dolu kısmı keser, yere değen noktayı saklar
const koy=(ad,w,h,f,yer=[w/2|0,h-30],ek={})=>{const t=new Tuval(w,h);f(t,...yer);const[a,b,c,e]=t.kutu();t.kes(a,b,c-a,e-b).yaz(`nesne/${ad}.png`);DF[ad]={dosya:`nesne/${ad}.png`,boy:[c-a,e-b],yer:[yer[0]-a,yer[1]-b],...ek}};
const altKes=(b,pay)=>{for(let j=Math.max(0,b.oy+pay|0);j<b.h;j++)for(let i=0;i<b.w;i++)b.d[(j*b.w+i)*4+3]=0;return b};
// ---- bayrak: direk ve bez ayrı. direk() ikisini birlikte kurar; bir türü çizdirmeyerek ayrılır
{const HP=Hacim.prototype,by0=HP.yuzey,bo0=HP.boru,ayB={L:[.72,.52,-.18],ay:{ort:.32,rim:2,isik:.75}};
 HP.yuzey=()=>{};koy('bayrak_direk',420,400,(t,x,y)=>t.res(altKes(nes(N.direk(.98),ayB),3),x,y),[90,360]);HP.yuzey=by0;HP.boru=()=>{};
 const n=12,kr=[];for(let k=0;k<n;k++){const p=k/n*Math.PI*2,t=new Tuval(420,400);t.res(nes(N.direk(.98,p,p,.30+.22*Math.sin(p)),ayB),90,360);kr.push(t)}HP.boru=bo0;
 let q=[1e9,1e9,0,0];for(const t of kr){const k=t.kutu();q=[Math.min(q[0],k[0]),Math.min(q[1],k[1]),Math.max(q[2],k[2]),Math.max(q[3],k[3])]}const w=q[2]-q[0]+4,h=q[3]-q[1]+4,s=new Tuval(w*n,h);kr.forEach((t,k)=>{const c=t.kes(q[0]-2,q[1]-2,w,h);for(let y=0;y<h;y++)s.d.set(c.d.subarray(y*w*4,(y+1)*w*4),(y*w*n+k*w)*4)});s.yaz('nesne/bayrak_bez.png');
 DF.bayrak_bez={dosya:'nesne/bayrak_bez.png',boy:[w*n,h],kare:n,kare_boyu:[w,h],kare_ms:100,yer:[90-q[0]+2,360-q[1]+2]}}
// ---- balbal, tekerlek
koy('balbal_1',260,300,(t,x,y)=>{t.res(altKes(nes(N.balbal(1,{eg:.17})),3),x,y);D.yigin(t,x-4,y,64,13,S,5)},[110,260]);
koy('balbal_2',260,300,(t,x,y)=>{t.res(altKes(nes(N.balbal(.86,{s:9,eg:-.09})),3),x,y);D.yigin(t,x+4,y,54,11,S,9)},[130,260]);
koy('balbal_uzak',120,90,(t,x,y)=>{t.res(altKes(nes(N.balbal(.24,{eg:-.1}),{pus:.5,ay:{rim:1}}),1),x-12,y);t.res(altKes(nes(N.balbal(.20,{eg:.08}),{pus:.53,ay:{rim:1}}),1),x+12,y-2)},[60,74],{kat:'uzak ova'});
// kağnı tekerleği: soğuk gri eski ahşap, sol yanı küle gömülü. Tuvalin boyu ve yere değen noktası sabit (196 x 130; 98, 121)
{const t=new Tuval(196,130),x=98,y=121,gri=O.mlz(['#1f2f3b','#2e414d','#40545f','#546870','#6a7c80'],['#7b8a8a','#94a09c','#b0b7ae','#cdd0c2'],'#e6e5d2');const b=altKes(boya(N.gomulu(1),{L:[.42,.60,.16],mlz:{...S.mz,[M.AHSAP]:gri},rim:2,yuz:1,gur:.5,dg:.5,ort:.30,golge:110,dolgu:S.dolgu,isik:.86}),1);t.res(b,x,y);
 // ahşabın yaşı: damar boyunca koyu yarıklar, kül tutmuş açık lekeler
 for(let j=0;j<130;j++)for(let i=0;i<196;i++){const q=(j*196+i)*4;if(!t.d[q+3])continue;const u=i+j*.10,v=j-i*.10;if(noise(u/3.1,v/34,41)>.80)t.kar(i,j,R('#22323d'),.55);else if(noise(u/15,v/9,42)>.70)t.kars(i,j,R('#a9b0a6'),.34,4)}
 // kül: solda tekerleğe yaslanan yüksek yığın, sağa doğru alçalır
 const m=S.kulYigin.map(R),uc=R(S.kulUc),kh=i=>{const a=Math.exp(-(((i-40)/(i<40?25:42))**2))*Math.min(1,Math.max(0,i)/22);return 9*Math.pow(Math.max(0,1-Math.abs(i-98)/98),.6)+50*a*(.90+.2*noise(i/19,3,4))};for(let i=0;i<196;i++){const h=kh(i),alt=Math.round(8*Math.max(0,1-((i-98)/98)**2));for(let j=Math.max(0,Math.ceil(y-h));j<y+alt&&j<130;j++){const d=j-(y-h),eg=kh(i+3)-kh(i-3);let v=.80-d/60*.42-eg*.022-(noise(i/17,j/6,5)-.5)*.42+(by(i,j)-.5)*.14;if(noise(i/4.2,j/3,6)>.83&&d>3)v-=.3;let c=m[Math.max(0,Math.min(m.length-1,Math.floor(v*m.length)))];if(d<1.4&&noise(i/12,2,7)>.34)c=karis(m[m.length-1],uc,.7);t.koy(i,j,c)}}
 t.yaz('nesne/kagni_tekeri.png');DF.kagni_tekeri={dosya:'nesne/kagni_tekeri.png',boy:[196,130],yer:[98,121]}}
koy('kul_yigini_1',260,80,(t,x,y)=>D.yigin(t,x,y,84,20,S,21),[130,60]);koy('kul_yigini_2',200,60,(t,x,y)=>D.yigin(t,x,y,46,12,S,33),[100,45]);
// ---- ot öbekleri: dipten uca eğilir; gölgelendirici dibi sabit tutup ucu sallar
const ot=(ad,L,en)=>koy(ad,300,140,(t,x,y)=>{for(const[dx,h,n,s,k]of L)D.tutam(t,x+dx,y,h,S.yel*.7,S.ot,s,{n,rim:S.otUc,kal:k||2.6,en:en||.6,az:.32})},[130,120]);
ot('ot_1',[[-10,13,8,11,2],[6,17,9,12,2],[20,11,7,13,2]],.8);ot('ot_2',[[-22,20,11,21],[-6,30,14,22],[12,26,13,23],[27,17,9,24]]);ot('ot_3',[[-34,24,12,31],[-17,38,15,32,2.8],[3,43,16,33,2.8],[21,33,14,34],[37,21,10,35]]);ot('ot_4',[[-6,44,14,41,2.8],[8,56,15,42,3],[18,34,11,43]],.46);ot('ot_5',[[-64,18,10,51],[-46,29,13,52],[-27,24,11,53],[-8,35,15,54],[13,27,12,55],[32,33,14,56],[52,21,10,57],[67,14,8,58,2]]);
// ---- çatlak taş
const catla=(Hn,L)=>{for(let y=0;y<Hn.h;y++)for(let x=0;x<Hn.w;x++){const i=y*Hn.w+x;if(!Hn.m[i])continue;const X=x-Hn.ox,Y=Hn.oy-y;for(const[x0,y0,e,b,w,s]of L){const dy=y0-Y;if(dy<0||dy>b)continue;const t=dy/b,d=Math.abs(X-x0-e*dy-(noise(dy/13,s,7)-noise(0,s,7))*22-(noise(dy/4,s,8)-.5)*4),g=w*Math.pow(1-t,.6)+.4;if(d<g){Hn.z[i]-=6;Hn.a[i]-=1.1}else if(d<g+1.6)Hn.a[i]+=.28}}return Hn};
const tas=(P,C,w=320,h=200,oy=150)=>{const Hn=new Hacim(w,h,w/2,oy,.1);for(const[x,y,a,b,c,s,m]of P)N.tasTop(Hn,[x,y,0],a,b,c,s,m||M.TAS);return altKes(nes(catla(Hn,C)),3)};
koy('catlak_tas_1',340,220,(t,x,y)=>{t.res(tas([[-34,26,44,42,34,3],[38,20,40,34,32,8]],[[-30,70,.10,70,2.6,1],[-12,48,.7,34,1.6,2],[34,56,-.25,54,2.4,3],[48,38,.6,26,1.4,4]]),x,y);D.yigin(t,x+4,y+1,74,9,S,3)},[170,170]);
koy('catlak_tas_2',340,220,(t,x,y)=>{t.res(tas([[0,16,58,27,30,12]],[[-16,44,.35,44,2.4,5],[2,32,-.8,30,1.5,6],[24,40,.15,40,2.0,7]]),x,y);D.yigin(t,x-6,y+1,52,7,S,4)},[170,170]);
koy('catlak_tas_3',340,220,(t,x,y)=>{t.res(tas([[-4,34,30,56,26,17],[26,12,24,20,20,19]],[[-6,92,.08,92,2.4,8],[4,60,.8,30,1.5,9]]),x,y);D.yigin(t,x+6,y+1,48,9,S,6)},[170,170]);
[[9,6,1],[13,8,2],[7,5,3],[17,10,4]].forEach(([a,b,s],i)=>koy('cakil_'+(i+1),80,60,(t,x,y)=>t.res(altKes(nes((()=>{const Hn=new Hacim(60,44,30,34,.1);N.tasTop(Hn,[0,b*.5,0],a,b,a*.8,s+60,s%2?M.TAS:M.IS);return Hn})(),{ay:{rim:1,golge:0}}),2),x,y),[40,44]));
// ---- kök: kıvrılarak incelen dallar. ust: toprağa bağlandığı yer
const kokH=(L,w,h,ox,oy,s0)=>{const Hn=new Hacim(w,h,ox,oy),r=rng(s0);const dal=(x,y,z,a,b,rr,k)=>{let p=[x,y,z];const n=Math.ceil(b/7);let ac=a;for(let i=1;i<=n;i++){const t=i/n;ac+=(noise(i*.35,k*7+s0,3)-.5)*.62+Math.sin(ac+Math.PI/2)*.035*(k?1:.6);const q=[p[0]+Math.cos(ac)*7,p[1]+Math.sin(ac)*7,z+Math.sin(i*.4+k)*4],r0=Math.max(.8,rr*(1-(i-1)/n)**.8),r1=Math.max(.7,rr*(1-t)**.8);Hn.boru(p,q,r0,r1,M.AHSAP,{s:k+3});if(r1>1.5&&r()<.20&&k<2)dal(q[0],q[1],z-2,ac+(r()<.5?-1:1)*r(.5,1.1),b*(1-t)*r(.5,.9),r1*.72,k+1);p=q}};for(const l of L)dal(...l,0);return Hn};
koy('kok_1',300,260,(t,x,y)=>t.res(nes(kokH([[-26,4,0,-1.2,120,6.5],[2,6,4,-1.75,150,8],[26,3,-2,-1.45,96,5]],260,240,130,30,5)),x,y),[150,40],{yer_notu:'üst uç: yarın üst kenarına asılır'});
koy('kok_2',300,200,(t,x,y)=>t.res(nes(kokH([[-4,2,0,.55,130,8.5],[-4,-16,4,.05,105,6],[-2,18,-3,.95,70,4.5]],260,190,40,120,11)),x,y),[50,120],{yer_notu:'sol uç: sola bakan ya da sağa bakan yar yüzünden çıkar, gerekirse çevrilir'});
koy('kok_3',320,160,(t,x,y)=>{const Hn=new Hacim(290,130,145,96);const P=(q)=>[-118+236*q,26*Math.sin(q*Math.PI*2.5+.2)*(1-q*.45)-1,0];let p=P(0);for(let i=1;i<=40;i++){const q=P(i/40),rr=8.5*Math.pow(1-i/42,.75)+1;Hn.boru(p,q,rr,rr*.98,M.AHSAP,{s:4});p=q}t.res(altKes(nes(Hn),4),x,y);D.yigin(t,x-52,y+2,30,8,S,2);D.yigin(t,x+38,y+2,26,7,S,8)},[160,110]);
// ---- ön plan otu: koyu, seyrek; boyu 100 pikseli geçmez
[[0,[[-34,60,10,1],[-14,84,13,2],[8,96,14,3],[30,72,11,4]]],[1,[[-20,54,9,11],[2,78,12,12],[22,60,9,13]]],[2,[[-60,50,9,21],[-38,72,11,22],[-12,90,13,23],[14,80,12,24],[40,64,10,25],[62,44,8,26]]]].forEach(([i,L])=>koy('on_ot_'+(i+1),340,160,(t,x,y)=>{for(const[dx,h,n,s]of L)D.tutam(t,x+dx,y,h,S.yel*.7,S.on,s+300,{n,rim:karis(S.onUc,S.on[3],.45),kal:4.2,en:.5,az:.13})},[150,140],{kat:'ön plan'}));
defter('nesne',DF);console.log(Object.keys(DF).length,'nesne');
