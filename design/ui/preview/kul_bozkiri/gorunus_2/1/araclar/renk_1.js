// 1 · Akşam altını: güneş dağın arkasında alçak, her şey arkadan aydınlanır. Düşman koyu.
const{RR,hex}=require('./t.js');
module.exports={
 toprak:{isik:[.60,.78],taban:.54,kon:.29,dip:.10,kat:[RR('#293032','#363635','#483d38','#5d493d','#745644','#8d684c','#b0885e'),RR('#2c3335','#3a3937','#4d413a','#624d40','#7a5b48','#947051','#b88f64')],
  tas:RR('#2b3233','#433c39','#5f4c41','#7b614e','#967760','#b08f70'),kemik:hex('#b9a283'),demir:hex('#3d4a50'),ahsap:hex('#7d5a3e'),koyu:[.62,.60,.72],derin:hex('#1a1020'),golge:hex('#1a2226'),arka:hex('#6d4640'),
  kabuk:RR('#7a4f44','#96664e','#b2805a','#cc9b66','#e2b673','#f0ca84'),kulUst:RR('#736d6a','#88837f','#96918c','#a29c96'),komur:hex('#3a3333'),kabukUc:[hex('#fff3bf'),hex('#ffdc8c')],cizgi:3.4,
  yanUc:[hex('#ffd27c'),hex('#c98247')],yanKal:4.2,altUc:hex('#8a5138'),kok:RR('#3a211f','#5a3527','#7d4e34','#a06d44'),catlak:RR('#1d0f16','#3a2020','#fff0b0')},
 // ova: dinlenen kül düzlüğü (gül-bej), kehribar ot adaları. pus: ufuktaki ışıklı hava
 ova:{kul:RR('#7b746e','#8b837b','#9c938a','#aaa196','#b7ad9f','#c3b8a7'),kulIz:hex('#666c80'),kulUc:hex('#f0e6cf'),yumusak:.075,is:1,iz:0,yanik:hex('#54433a'),duman:hex('#8d6f60'),dumanIsik:hex('#e8b987'),
  ot:RR('#b8843f','#c79448','#d5a452','#e0b25c','#eac16c'),otUc:[hex('#efcc7e'),hex('#e3b25a')],otDip:hex('#6e4024'),golge:hex('#6c6e80'),pus:hex('#fbd996'),pusGuc:.86,
  tepe:RR('#a98874','#b9977a','#caa782','#d9b78a'),tepeUc:hex('#ffe6a8'),silu:hex('#4c3236'),siluUc:hex('#ffd98a')},
 // eşya: sıçranan taş en açık ve korlu; süs taşlar ovanın pusunda; kırılanın çatlağından ışık sızar
 esya:{isik:[.45,.85],gunes:[0,-1],
  sicrama:RR('#8a8198','#a79ca1','#c2b5a6','#d8c8aa','#e6d5b0','#f0dfb8'),sicramaDis:hex('#4f3529'),sicramaAltin:hex('#f6c878'),sicramaGolge:hex('#8c84a0'),yanIsik:1.45,sicramaUc:hex('#ffe6a2'),kor:RR('#ff7a22','#ffb03a','#ffe28a'),korIsik:hex('#ff8a35'),oyuk:RR('#2a161c','#4a2a28'),bez:RR('#6d141f','#9c1b26','#c92a2b','#e6432f','#fb7448'),
  sus:RR('#8d6541','#977048','#a37b52','#ae875c','#b99266'),susUc:hex('#ffe2a4'),
  kirilan:RR('#3d3140','#54444f','#6d5a5f','#867271','#9d8b84'),kirilanUc:hex('#ffe6a6'),kirikUc:hex('#f0c98e'),kirikKoyu:hex('#2c1b22'),sizinti:[hex('#fff7c8'),hex('#ffc24e')],
  ahsap:RR('#402623','#5c372a','#7a4b33','#98633f','#b57e4f','#cf9a63'),ahsapUc:hex('#ffdf98'),
  kum:RR('#3f393a','#706a68','#88837f','#97928d','#a39e97'),kumUc:hex('#cda877'),ot:RR('#6b3f22','#92602b','#bd8534','#e2ab47','#ffd673','#ffeeb0'),
  ayak:RR('#6f5c55','#866c5e','#9d7d69','#b38f75','#c8a283','#dab593'),ayakUc:hex('#ffdfa0'),alt:RR('#2c3334','#3f3a37','#5b483c','#785a44','#967150','#b48d63'),kece:RR('#5f4334','#775541','#906a50','#aa8261','#c49c77'),keceIp:RR('#4c352a','#8c6c4c','#d0ab78'),kafes:RR('#53403a','#6c5548','#87705c'),ici:RR('#6c5145','#7f6252','#947660'),kalintiUc:hex('#ffe9b4'),kalintiPus:hex('#eec793'),kalintiKum:RR('#6e6661','#827a74','#938b84'),duman:[hex('#b79a8a'),hex('#e6c6a2')],izAhsap:RR('#33312f','#4a3f38','#6b5644','#8a6d52'),izKemik:RR('#4f473f','#776857','#a08c71','#c4ab88'),izDemir:RR('#222e33','#36454a','#55666a','#7f8d8b'),izKok:RR('#3a302b','#5f4938','#8a6a4c'),direk:RR('#3b2424','#54332b','#704636','#8d5d43','#a97653'),direkUc:hex('#ffd78c'),ip:RR('#4a3026','#8a6544','#b98f5f','#e2bd85')},
 // gök: tepede soluk petrol, ortada gül kurusu, ufukta altın. gunesYer: sun.png içindeki merkez
 gok:{gecis:[[-.37,hex('#3c6076')],[0,hex('#4f7480')],[.26,hex('#8a8f88')],[.46,hex('#c99e80')],[.66,hex('#efb277')],[.86,hex('#fbcf86')],[1,hex('#ffe4a6')],[1.7,hex('#ffe4a6')]],
  gunesYer:[748,612],r:72,disk:[hex('#fffbe0'),hex('#ffefb4')],hale:.62,isin:.42,haleRenk:[hex('#fff0b6'),hex('#ffc978')],
  tel:[[0,hex('#8f7464')],[.35,hex('#cb8455')],[.7,hex('#f7b27a')],[1,hex('#ffd796')]],telGuc:.42,ovaIsik:.55,ovaRenk:hex('#fff0b4'),onOt:RR('#241419','#3a2020','#5a3324','#8a552c','#d49a45','#ffd97c')},
};
