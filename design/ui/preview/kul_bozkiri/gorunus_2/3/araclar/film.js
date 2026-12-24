// Döngü kareleri: node film.js <a|b> <renk> <klasör> <kare sayısı> <iş no> <iş sayısı>
const{ciz}=require('./kur.js'),fs=require('fs');const[,,ad,r,K,n,b,k]=process.argv;fs.mkdirSync(K,{recursive:true});for(let i=+b;i<+n;i+=+k)ciz(ad,r,{t:i/n*7,o:2,can:1}).yaz(`${K}/k_${String(i).padStart(4,'0')}.png`,2);console.log('bitti',b);
