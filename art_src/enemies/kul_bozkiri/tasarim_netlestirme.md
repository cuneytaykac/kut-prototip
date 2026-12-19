# Körmös ve Kül Domuzu: netleştirme (19 Aralık 2026, yeni yön)

Üretim yapılmadı, 0 kredi. Sayfa: `tasarim_netlestirme.png`.

**Kullanıcının kararı (Şef aktardı):** "mavideki detaylar hoşuma gitti, ama rengi mavi olmasın, karakterler ezik olmasın, heybetli olsun, tasarımları iyi olacak şekilde tasarlat, savaşçı ruhları olsun". Temel v2. v1'in kambur işçisi geçersiz. `design/story/dusman-gorunus-kul-bozkiri.md` hâlâ kambur işçi diyor; Şef düzelttirecek, çelişirse bu dosya geçerli.

## Yerel deneme ne gösterdi?
- **Renk tuttu.** v2'nin bütün ayrıntıları duruyor, mavi gitti. Renk için kredi harcamaya gerek yok.
  - **A · Kül grisi (önerim):** çıraktan en net ayrılan; "düşman soğuk" kuralına uyan tek ton.
  - **B · Biraz sıcak gri:** taş gibi, hoş; ama kurala göre sınırda.
  - **C · v1'in grisi:** pembeye kayıyor, çırağın kahvesine yaklaşıyor. Önermiyorum.
- **Işık:** 1 (küçük, kırık oyukta) oyun boyunda az görünür ama saldırıdaki turkuaz parlama net ayrışır. 2 (büyük, mat) uzaktan seçilir, ama taş bir düğme gibi duruyor. Önerim 1.
- **Renkle düzelmeyenler:** domuzun gergedan kafası ve kısa boyu; Körmös'ün göz çukuru ve silahı omzuna yaslaması.
- Ufak leke: domuzun ön ayaklarının arasında v2'nin gölgesinden kalan birkaç piksel var; tasarıma ait değil.

## Devamı nerede
Tasarım, silah seçenekleri, Baş Körmös farkı, referanslar, kesin istemler ve plan artık `kormos_tasarim.md` ve `kul_domuzu_tasarim.md` içinde; görseli `taslak_v1.png`. Bu dosyada yalnız gri ton ve ışık karşılaştırması geçerlidir.

## Betikler
`tools/netlestirme.py` bu sayfayı, `tools/taslak.py` taslağı ve `referans/` resimlerini yazar; ikisi de `kes.py`, `duzeltme.py`, `karalama.py` betiklerine dayanır. Referanslar oyuna girmez.
