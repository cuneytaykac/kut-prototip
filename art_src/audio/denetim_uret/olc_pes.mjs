// Davul gibi mi: 250 Hz altının payı, tek perdede toplanması ve sönme süresi. Çalıştırma: node olc_pes.mjs <takım klasörü>
import { fft, oyundan } from "./olc_dovus.mjs"; import { oku } from "../kirilma_uret/nesne.mjs"; import fs from "fs";
const R=44100,N=32768,db=x=>10*Math.log10(x+1e-14);
const bak=(ad,s)=>{const re=new Float64Array(N),im=new Float64Array(N);re.set(s.subarray(0,N));fft(re,im);const g=i=>re[i]**2+im[i]**2;let L=0,T=0;for(let i=40*N/R|0;i<16000*N/R;i++){const p=g(i);T+=p;if(i*R/N<250)L+=p}let e=0,f=0;for(let c=45;c<250;c*=2**(1/24)){let t=0;for(let i=Math.ceil(c/2**(1/12)*N/R);i<c*2**(1/12)*N/R;i++)t+=g(i);if(t>e){e=t;f=c}}
 // alt bant sonmesi: 4. derece pes suzgec
 let x=Float64Array.from(s);for(const Q of[0.54,1.31]){const w=2*Math.PI*250/R,a=Math.sin(w)/2/Q,c=Math.cos(w),a0=1+a;let x1=0,x2=0,y1=0,y2=0;x=x.map(v=>{const y=((1-c)/2*v+(1-c)*x1+(1-c)/2*x2+2*c*y1-(1-a)*y2)/a0;x2=x1;x1=v;y2=y1;y1=y;return y})}
 const n=R*.01|0,z=[];for(let i=0;i+n<=x.length;i+=n){let t=0;for(let k=0;k<n;k++)t+=x[i+k]**2;z.push(db(t/n))}const m=Math.max(...z),y=z.indexOf(m);let k=y;while(k<z.length&&z[k]>m-20)k++;
 console.log(ad.padEnd(15),"pes payi %"+(100*L/T).toFixed(0).padStart(3),"  pesin tek perdede toplanan kismi %"+(100*e/L).toFixed(0).padStart(3)+" @"+f.toFixed(0),"  pes 20 dB inis",(k-y)*10,"ms   pes duzeyi",m.toFixed(0))};
for(const a of["trial/parry_hard","trial/parry","audio/sword/cakis"])for(const[n,s]of oyundan(a))bak(n,s);
for(const f of fs.readdirSync(process.argv[2]).filter(f=>/^(isabet|olum|parry|dash)/.test(f)))bak(f.slice(0,-4),oku(process.argv[2]+"/"+f));
