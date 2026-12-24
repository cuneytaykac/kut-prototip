{const W=430,H=320,G=304,k=new Kagit(W,H),K=(x,y,s)=>.55+(N(x,s,26,9,s)-.5)*.5;
 // içi: arkadaki duvarın gölgesi
 k.cok([[200,G],[204,190],[236,166],[300,196],[352,232],[372,G]],3,(x,y)=>.30+(y-160)/150*.35);
 // kafes (kerege): çapraz çıtalar, üst kıyısı çökük
 const ust=x=>x<250?178+(x-200)*.25:190+(x-250)*.42+(x>330?(x-330)*.5:0);for(let i=-9;i<17;i++)for(const e of[1,-1]){const x0=196+i*19;let on=0;for(let j=0;j<=130;j++){const x=x0+e*j*.62,y=G-j;if(x<202||x>378||y<ust(x)||(hash(i,e+2,8)<.16&&j>50))continue;k.k(x,y,2,.55);k.k(x+1,y,2,.40);k.k(x+2,y,2,.25)}}
 for(let x=204;x<372;x++){const y=ust(x);for(let j=0;j<4;j++)k.k(x,y+j,2,.7-j*.15)}
 // çatı halkası (tünük), eğilmiş; sırıklar: kimi yerinde, kimi kırık, kimi yere düşmüş
 for(const[x1,y1,k1]of[[250,184,1],[284,204,1],[318,222,.62],[350,242,1],[368,266,.45],[226,176,1]]){const a=196,b=74;k.ciz(a,b,kar(a,x1,k1),kar(b,y1,k1),6,5,2,(u)=>.6-u*.3)}k.ciz(268,214,414,300,6,5,2,(u)=>.6-u*.3);k.ciz(330,240,424,G-2,5,4,2,(u)=>.55-u*.3);k.ciz(306,250,300,G,5,5,2,.5);
 for(let a=0;a<6.283;a+=.012){const x=172+44*Math.cos(a),y=66+13*Math.sin(a)+Math.cos(a)*7;for(let j=0;j<7;j++)k.k(x,y+j,2,.75-j*.09)}k.ciz(136,60,208,76,4,4,2,.6);k.ciz(166,54,178,82,4,4,2,.6);
 const t=new T(W,H);k.boya(t,0,0,{2:{r:C.kafes,uc:C.kalintiUc,kal:1},3:{r:C.ici}},{yon:[1,-1],kal:2});
 // keçe: gövde silindir, çatı halkaya toplanır. Kıvrımlar iplerde büzülür, aralarda bel verir
 const SC=186,CX=y=>y<SC?kar(172,190,kis((y-66)/(SC-66))):190,RY=y=>y<SC?kar(46,166,Math.pow(kis((y-66)/(SC-66)),.88)):166+(N(y,3,60,9,41)-.5)*5,IP=[204,246,286],sag=y=>{const a=kis((y-70)/(G-70));return kar(214,236,a)+26*Math.sin(a*7.5+.6)*(.4+.6*a)+(N(y,5,11,9,42)-.5)*24+(N(y,5,4,9,43)-.5)*7},etek=x=>G-3-9*Math.max(0,N(x,7,52,9,44)-.45)*2-3*N(x,7,9,9,45);
 const DL=[[90,236,15,34],[176,148,9,27],[131,262,6,13]],dq=(x,y,a,b,r1,r2)=>{const v=(y-b)/r2,X=x-a-v*5,ge=v<0?1-.55*v*v:1;return Math.hypot(X/(r1*Math.max(.25,ge)),v)+(N(x,y,7,26,47)-.5)*.75+(N(x,y,3,9,48)-.5)*.42},ip_=(x,y)=>{for(let i=0;i<IP.length;i++){const u=(x-190)/166,Yi=IP[i]+Math.sqrt(Math.max(0,1-u*u))*9-9+(N(x,i*9,40,9,46)-.5)*3,d=y-Yi;if(Math.abs(d)<11)return[d,i]}return null};
 const f=(x,y)=>{if(y<62||y>etek(x))return null;const R=RY(y),u=(x-CX(y))/R;if(u<=-1||x>sag(y)||u>=1)return null;for(const[a,b,r1,r2]of DL){const q=dq(x,y,a,b,r1,r2);if(q<1)return null}
  let z=Math.sqrt(1-u*u)*R*.34,ek=0;const an=Math.asin(kis(u,-1,1)),cati=y<SC,p=ip_(x,y);
  // büzülme: ipe yakın sık ve keskin, uzakta geniş ve yayvan
  const yak=p?1-Math.abs(p[0])/11:0,A=an*(cati?15:13)+(N(an*40,y,9,70,48)-.5)*(cati?2.4:3.6),k1=Math.abs(mod(A,2)-1)*2-1,k2=Math.abs(mod(A*1.9+.7,2)-1)*2-1;z+=(k1*4.6+k2*1.7)*(cati?kis((y-66)/50)*.9+.15:1)*(1+yak*.5);z+=(N(x,y,34,22,49)-.5)*5;
  if(!cati){let en=99;for(const q of IP)if(q>y)en=Math.min(en,q-y);if(en<40)z+=3.2*Math.sin(kis(1-en/40)*3.14)}/* ipin üstünde bel veren kumaş */
  if(cati&&y>SC-9){z+=3.5;ek-=.02}if(!cati&&y<SC+7)ek-=.20*(1-(y-SC)/7);/* saçak gölgesi */
  const dk=Math.abs(an+.42+(y-60)*.0009-(N(y,9,30,9,50)-.5)*.05)*R;if(dk<2)z-=3.5;else if(an>-.42&&dk<16)z+=2.6*(1-dk/16);/* üst üste binen iki keçenin kıyısı */
  if(p){if(Math.abs(p[0])<2.6)return[z+5-Math.abs(p[0]),4,((x*1+p[0]*1.5|0)%6<3?.16:-.10)];z-=5*yak;ek-=p[0]>0?.12*yak:.03*yak}
  if(cati)for(const q of[-.95,-.12,.55]){const d=(an-q)*R*.92;if(Math.abs(d)<2.2)return[z+4,4,((y+d*1.5|0)%6<3?.16:-.10)]}
  const ky=sag(y)-x;if(ky<7){z+=2.4*(7-ky)*.5;ek+=.05}if(etek(x)-y<5)z-=(5-(etek(x)-y))*1.2;for(const[a,b,r1,r2]of DL){const q=dq(x,y,a,b,r1,r2);if(q<1.75){const ya=kis((1.75-q)/.6);ek-=.20*ya;z+=2.2*Math.sin(ya*3.14)-1.6*ya;if(q<1.10+.30*N(x,y,5,11,55))return[z-1.2,5,-.12+(N(x,y,4,9,56)-.5)*.3];if(q<1.38+.3*N(x,y,6,14,57))return[z,6,ek*.5+(N(x,y,5,9,58)-.5)*.2]}}return[z,1,ek+(F(x,y,46,34,51,2)-.5)*.16]};
 const hx_=h=>[1,3,5].map(i=>parseInt(h.slice(i,i+2),16)),YN1=['#1c1816','#28201b','#372a22','#49372b','#5d4736'].map(hx_),YN2=['#3a2e26','#4f3f33','#655241','#7b6550','#907860'].map(hx_);const pusla=(c,x,y)=>karis(c,C.kalintiPus,.10+.34*kis((y-G+84)/84)),RK={1:{r:C.kece,uc:C.kalintiUc},4:{r:C.keceIp,uc:null},5:{r:YN1,uc:null},6:{r:YN2,uc:null}};
 // deliklerin arkası karanlık
 for(const[a,b,r1,r2]of DL)for(let y=-r2*1.9|0;y<=r2*1.7;y++)for(let x=-r1*2.6|0;x<=r1*2.6;x++){const X=a+x,Y=b+y;if(dq(X,Y,a,b,r1,r2)>1.25)continue;let c=karis(P.derin,P.kece[0],kis(.12+(y/r2+1)*.22));const m1=mod(X+Y*.62,17),m2=mod(X-Y*.62+4,17);if(m2<3)c=karis(c,C.kafes[2],m2<1?.75:.5);if(m1<3)c=karis(c,C.kafes[3],m1<1?.95:.7);t.koy(X,Y,c)}
 t.bas(kabart(W,H,f,RK,{taban:.47,kon:.52,kal:2,gunes:[1,-1],ek:pusla}),0,0);
 // sarkan parçalar: yırtık kıyıdan dökülen, ucu kıvrık şeritler
 for(const[x0,y0,L,w,eg,s]of[[226,112,84,22,.32,1],[238,164,66,17,.18,2],[214,96,42,13,.55,3],[250,214,58,15,-.10,4]]){const g=(x,y)=>{const u=(y-y0-(x-x0)*.35)/L;if(u<0||u>1)return null;const c=x0+eg*(y-y0)+Math.sin(u*4+s)*5*u,q=(x-c)/(w*.5*(1-.55*u*u)*(1+.25*(N(y,s*9,7,9,52)-.5)*2));if(Math.abs(q)>=1||(u>.82&&Math.abs(q-.2)<(u-.82)*3))return null;return[Math.sqrt(1-q*q)*3+4*Math.sin(q*3.4+u*3+s),1,-.05-.14*u+(q>.4?-.10:0)]};t.bas(kabart(W,H,g,RK,{taban:.45,kon:.5,kal:1,gunes:[1,-1],ek:pusla}),0,0)}
 // yere yığılmış keçe: kat kat
 t.bas(kabart(W,H,(x,y)=>{const u=(x-346)/62;if(Math.abs(u)>=1)return null;const h=34*Math.pow(1-u*u,.7)*(.8+.4*N(x,1,20,9,53)),d=G+1-y;if(d<0||d>h)return null;const q=d/h+(N(x,y,30,9,54)-.5)*.5;return[8*Math.sin(q*9)+6*Math.sqrt(1-u*u),1,-.08*Math.cos(q*9)]},RK,{taban:.42,kon:.5,kal:1,gunes:[1,-1],ek:pusla}),0,0);
 kum(t,190,G,176,9,C.kalintiKum);kum(t,96,G+3,92,12,C.kalintiKum);Y('yikik_cadir',t);
}