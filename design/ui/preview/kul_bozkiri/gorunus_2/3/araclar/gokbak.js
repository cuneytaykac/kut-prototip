// yalnız gök: node gokbak.js a|b çıktı.png [t]
const fs=require('fs');const{ciz}=require('./kur.js');const[,,s,c,t='0']=process.argv;const z=Date.now();ciz(s,'kul',{t:+t,dusmansiz:1}).yaz(c);console.log(Date.now()-z,'ms');
