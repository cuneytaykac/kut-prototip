// 3 · Yırtık gök: petrol bulut örtüsü bir yerinden yırtılmış, oradan altın ışık iner. Açık kemik düşman koyu fonda.
const{RR,hex}=require('./t.js');
module.exports={
 toprak:{isik:[-.55,.80],taban:.54,kon:.32,dip:.10,kat:[RR('#1f3138','#2b3e43','#3f4746','#5a5349','#7a664e','#a08056','#cfa364'),RR('#22353b','#304347','#464b48','#61584b','#826c51','#a98759','#d8ac6a')],
  tas:RR('#2b3f45','#42504f','#5d5f57','#7b7360','#9d8a69','#c4a676'),kemik:hex('#c9b48c'),demir:hex('#3d5a63'),ahsap:hex('#80643f'),koyu:[.76,.82,.90],derin:hex('#1f3843'),golge:hex('#142329'),arka:hex('#3d5a62'),
  kabuk:RR('#59564e','#7a6b54','#9c825c','#bf9a63','#dab271','#edc981'),kulUst:RR('#5d6365','#747a7a','#878b89','#969995'),komur:hex('#2b3437'),kabukUc:[hex('#fff0b4'),hex('#ffd272')],cizgi:3.4,
  yanUc:[hex('#ffcf6e'),hex('#c98d4a')],yanKal:4.2,altUc:hex('#7d6a4a'),kok:RR('#22303a','#46443c','#6d5a40','#957548'),catlak:RR('#101a22','#26343a','#ffe9a4')},
 // ova: fırtına gölgesinde petrol-kül, içinde altın ışık havuzları. isik: aynı biçimlerin güneş gören renkleri
 ova:{kul:RR('#212d34','#27343b','#2e3c43','#36454a','#3f4d51','#495756'),kulIz:hex('#24333a'),kulUc:hex('#8d9a94'),yumusak:.07,is:1,iz:0,yanik:hex('#121b1f'),duman:hex('#33596a'),dumanIsik:hex('#5f858a'),
  ot:RR('#25231b','#2e291f','#393122','#454025','#52462b'),otUc:[hex('#8f7a40'),hex('#705f35')],otDip:hex('#1a2120'),golge:hex('#1b2a31'),pus:hex('#21434f'),pusGuc:.52,
  tepe:RR('#1b3a46','#21444f','#274d59','#2e5661'),tepeUc:hex('#d9b878'),silu:hex('#12232b'),siluUc:hex('#d6b06a'),
  isik:{kul:RR('#806640','#967648','#ae8a51','#c29c5b','#d2ad68','#e2c07c'),ot:RR('#7c5a24','#916a28','#a87c2e','#c09036','#d6a640'),otUc:[hex('#ffe08a'),hex('#e8b850')],otDip:hex('#4a3a22'),golge:hex('#6b5534')}},
 esya:{isik:[-.50,.82],gunes:[-1,-1],
  sicrama:RR('#6c7f86','#93a1a1','#b9bcb1','#d5d0bb','#e6dec4','#f2e8cd'),sicramaDis:hex('#33271f'),sicramaAltin:hex('#ffcd7a'),sicramaGolge:hex('#577380'),yanIsik:1.3,sicramaUc:hex('#ffe6a2'),kor:RR('#ff7a22','#ffb03a','#ffe28a'),korIsik:hex('#ff8a35'),oyuk:RR('#1a2229','#3a3230'),bez:RR('#7a141c','#b01f24','#dd3a26','#f5602c','#ff9148'),
  sus:RR('#4a6266','#566e70','#627a7a','#6e8580','#7b8f86'),susUc:hex('#c9c08c'),
  kirilan:RR('#352d30','#54443d','#7b614b','#a78057','#d3a669'),kirilanUc:hex('#ffe3a0'),kirikUc:hex('#ffd98c'),kirikKoyu:hex('#1a262d'),sizinti:[hex('#fff3b8'),hex('#ffbf48')],
  ahsap:RR('#37302c','#553f2f','#775336','#9a6b3e','#bd8848','#dcaa5c'),ahsapUc:hex('#ffdc8c'),
  kum:RR('#30393d','#5e6668','#757b7b','#888d8a','#979a95'),kumUc:hex('#cbb07a'),ot:RR('#4a3e2e','#7a6032','#ad863b','#d9ac47','#f7d064','#fff0a8'),
  ayak:RR('#33454b','#435357','#565f5c','#6d6c5f','#8b8068','#b09c71'),ayakUc:hex('#ffdb8a'),alt:RR('#22343a','#324246','#4b4e49','#6b604c','#907750','#ba965c'),keceIp:RR('#262a2b','#6b5f4b','#a89165'),kece:RR('#373b3c','#494945','#5c574e','#71685a','#887a66'),kafes:RR('#2c3b40','#3d4b4d','#525d5a'),ici:RR('#2f4148','#3a4d52','#46595b'),kalintiUc:hex('#f0cd88'),kalintiPus:hex('#34545e'),kalintiKum:RR('#465459','#58656a','#6a7576'),duman:[hex('#5f828b'),hex('#9fae9f')],
  izAhsap:RR('#2a3436','#45453c','#6a5b43','#8f7750'),izKemik:RR('#45524f','#717562','#a29c7c','#cdbf94'),izDemir:RR('#1d333c','#33505a','#55757c','#86a09f'),izKok:RR('#2a3736','#58543f','#8a7549'),
  direk:RR('#2f2e30','#4c3f35','#6c553c','#8f6f45','#b48f55'),direkUc:hex('#ffd884'),ip:RR('#37342e','#776140','#ae8e55','#e2c07c')},
 // gök: ışık yırtıktan gelir. govde: bulut duvarının gölge tonları, aydin: yırtığa bakan yüzler
 gok:{gecis:[[-.37,hex('#1d4a5c')],[.2,hex('#2a6272')],[.6,hex('#4a8a8c')],[.85,hex('#8db39a')],[1,hex('#e2c582')],[1.7,hex('#e2c582')]],
  govde:RR('#21475b','#285367','#305f71','#396a7a','#437684','#4e818b','#5c8e93','#719f9b'),aydin:RR('#55858a','#76998f','#a1a986','#cdb77a','#ebc474','#f8ca76','#fccf78'),yarik:[hex('#fff8d8'),hex('#fff2c2'),hex('#ffecb2'),hex('#ffe6a4')],
  ortu:['#ffe6a4','#f8d28a','#e6bb7a','#c5a97a','#9a9d82','#6f8f87','#518289','#437684'].map(hex),
  serit:['#ffdf98','#efc27e','#c9a679','#98957d','#6d8884'].map(hex),
  tel:[[0,hex('#2f6472')],[.35,hex('#4d858a')],[.7,hex('#c99a68')],[1,hex('#f0bd74')]],telGuc:.26,ovaIsik:.85,ovaRenk:hex('#ffdf86'),onOt:RR('#141f26','#262c2c','#4a4030','#7d6236','#c99a42','#ffd970')},
};
