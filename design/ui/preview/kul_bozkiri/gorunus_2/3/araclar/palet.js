// Yırtık gök: tek palet. Beş aile: kaya-kül, ahşap-keçe, altın, petrol, al. Sahnedeki her nesne rengini yalnız buradan alır.
const{RR,hex}=require('./t.js');
module.exports={
 kaya:RR('#252a2e','#373937','#4c473f','#615546','#786751','#907b5e','#a7906e','#bfa77f','#d4bd93','#e7d3aa'),
 kul:RR('#4d5355','#62686a','#797d7b','#90928c','#a7a69c','#bdbaad','#d0ccbd'),
 ahsap:RR('#26211f','#382e28','#4e3f34','#665141','#7f6650','#997c61','#b59675','#cfb28d'),
 kece:RR('#2c2a29','#403b37','#564e46','#6d6256','#857767','#9e8e7a','#b8a78f'),
 ot:RR('#3f3524','#5d4b2b','#806635','#a58342','#c6a052','#e1bd69','#f5d98f'),
 petrol:RR('#19323f','#234756','#305d6c','#437580','#5d8d93','#7fa7a7','#a5c2ba'),
 al:RR('#4a0f1a','#7d1824','#b0232b','#d8392f','#f2614a','#ff9478'),
 isik:RR('#e9b765','#ffd98a','#ffe9b4','#fff6da'),
 komur:hex('#262a2c'),is:hex('#30302f'),taze:hex('#c9b797'),derin:hex('#26343a')};
