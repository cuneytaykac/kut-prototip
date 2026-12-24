// Akşam altını: sahnenin bütün renkleri tek yerde. Beş aile: toprak, altın, kül, gece mavisi, al.
// g: gölgedeki ön yüz · i: güneşe dönük yüz · k: parlak kenar · c: kuytu
const oran=(q,...x)=>({...q,...Object.assign({},...x)});
module.exports={
 // güneş dağın arkasında ve alçak: ön yüzler gölgede, yalnız yukarı bakan yüzler ve kenarlar altın. Yan kenar ışığı sahne kurulurken güneşin yerine göre eklenir
 ISIK:[.10,.93,-.10],DOLGU:[-.42,.40,.55],
 // toprak ailesi: kaya, ahşap, toprak
 kaya:{g:['#2a1d1f','#3c2a28','#523a30','#6a4c3a','#836047'],i:['#8f694b','#a97f57','#c79c67','#e5c07f'],k:'#ffdf9c',c:'#1f151a'},
 toprak:{g:['#2c1c1b','#402922','#583a2b','#714d37','#8a6146'],i:['#94694a','#ad8055','#c89d66','#e3bd7c'],k:'#ffdc98',c:'#21151a'},
 taze:{g:['#4a3630','#6b4f3f','#8b6a52'],i:['#a68263','#c9a57a','#ead0a0'],k:'#ffe9b8',c:'#1f151a'},          // kırığın taze yüzü
 ahsap:{g:['#2d211f','#47332b','#66493a','#856148','#a07a59'],i:['#a47c57','#c09769','#dcb882','#f5dba6'],k:'#ffe6ac',c:'#20171a'},
 // altın ailesi: ot, keçenin ışıklı yüzü
 kece:{g:['#3a2d2b','#584741','#786557','#97836c','#b09b80'],i:['#b89f7e','#d3bb93','#ead4a8','#faebc4'],k:'#fff2cc',c:'#271c1e'},
 ot:['#5d3b24','#8d5f2e','#bf8a39','#e5b551','#ffdb7c'],otUc:'#fff0b6',otYanik:['#2b2020','#41302b','#5f483a','#806350'],
 ip:{g:['#40302a','#6b5140','#94734f'],i:['#a5825a','#cba873','#ecd29b'],k:'#ffe9b4',c:'#241a1c'},
 // kül ailesi
 kul:{g:['#5c4f4b','#786a64','#91827a'],i:['#a09085','#b5a495','#cab9a5','#e0cfb5'],k:'#f6e4c0',c:'#352b2c'},
 komur:{g:['#1e181b','#2a2224','#3a2f2f'],i:['#4a3c39','#5f4d46','#7d6757'],k:'#c79a6a',c:'#151115'},
 kemik:{g:['#4c3e38','#75624f','#9c876b'],i:['#b09a7a','#cdb893','#e8d7b0'],k:'#fff0c8',c:'#2a1f20'},
 // gece mavisi ailesi: demir, düşman
 demir:{g:['#161a25','#242b3a','#374052'],i:['#4d5868','#7a8490','#b5b6ae'],k:'#ffe2ac',c:'#0f1119'},
 // al ailesi: yalnız çırak, sıçrama bezi ve köz
 al:{g:['#4c101a','#7a1822','#a52128','#c62f2b'],i:['#d23a2d','#ec5538','#ff8052'],k:'#ffb277',c:'#3a0c16'},
 koz:['#7e1f14','#d8481c','#ff8a2e','#ffd070'],
 // hava
 pus:'#f2c283',pusUzak:'#fbcb84',gunes:'#fffbe6',hale:'#ffe9ae',
 gok:[[-.37,'#2f6078'],[0,'#467885'],[.22,'#7f8c90'],[.40,'#c19280'],[.58,'#ec9a66'],[.76,'#fbb566'],[.90,'#ffcd7e'],[1,'#ffdc94'],[1.7,'#ffdc94']],
};
