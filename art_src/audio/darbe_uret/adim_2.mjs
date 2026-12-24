// Koşu adımı, ikinci hâl (24 Aralık: kullanıcı ilk adımı beğenmedi). Kredi harcamaz, eldeki kayıtlardan kurulur. Katmanın yazılışı ../kirilma_uret/agir.mjs başında.
// Çalıştırma: node adim_2.mjs [ana klasör]   -> varsayılan ../setler; içine adim_a ve adim_b açar. İlk hâl (adim_direnc.mjs) yerinde durur.
// İlkinden ayrılan: ayak bir kez değer (topuk ve uç ayrı vurmaz), bez ve kuru ot yok, iki ayak aynı perdede, sekiz çeşit, daha kısık. Tahta basamak için ayrı dört ses.
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { kur, yaz } from "../kirilma_uret/agir.mjs";
const KOK = path.dirname(fileURLToPath(import.meta.url));
// Basış: [kayıt, ms, hız]. Yere düşen topakların boğuk toku, 150-800 Hz. Perdesi dar olan alınmadı: saniyede üç kez vurunca davul gibi durur, davul reddedildi
const BAS = [["tas_kaynak_1", 939, 0.85], ["teker_3", 867, 0.8], ["yer_kaynak_1", 1080, 1.0], ["tas_kaynak_1", 746, 0.8], ["yer_kaynak_1", 1080, 0.88], ["tas_kaynak_1", 939, 0.95], ["teker_3", 867, 0.9], ["yer_kaynak_1", 549, 0.7]];
// Toprak: dökülen ince toprağın düz akan yeri, vuruşu yok; her çeşitte başka parçası
const TOP = [720, 990, 610, 800, 560, 930, 660, 870];
const bas = (i, d, k = {}) => [BAS[i][0], BAS[i][1], 62, { d, alt: 150, ust: 800, sonus: 24, gir: 3, hiz: BAS[i][2], ...k }];
const top = (i, d, k = {}) => ["govde_kaynak_2_dokulme", TOP[i], 125, { d, alt: 350, ust: 2800, sonus: 36, gir: 6, cik: 60, ...k }];
// Tahta basamak: küçük tahta topakların boş toku, tizi kesik; altında aynı boğuk basış
const TAH = [[1604, 0.72], [1811, 0.8], [1988, 0.76], [1604, 0.82]];
const tah = (i, d, k = {}) => ["parca_tahta_1", TAH[i][0], 60, { d, alt: 170, ust: 1300, sonus: 24, gir: 3, hiz: TAH[i][1], ...k }];
const sekiz = [...BAS.keys()], dort = [0, 1, 2, 3];
export const TARIF = {
  // a: basış ve altında ezilen ince toprak
  adim_a: { adim: { L: -34, T: -21, m: 130, son: 50, al: sekiz.map(i => [bas(i, 0), top(i, -5)]) }, adim_tahta: { L: -34, T: -21, m: 110, son: 40, al: dort.map(i => [tah(i, 0), bas(i, -5), top(i, -14)]) } },
  // b: tok yok; yalnız ayağın altında savrulan ince toprak
  adim_b: { adim: { L: -36, T: -23, m: 130, son: 50, al: sekiz.map(i => [top(i, 0, { alt: 300, ust: 2000, gir: 9 }), bas(i, -9)]) }, adim_tahta: { L: -36, T: -23, m: 110, son: 40, al: dort.map(i => [tah(i, 0, { ust: 900, gir: 6 }), top(i, -7)]) } },
};
if (path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const ana = process.argv[2] ?? path.join(KOK, "../setler");
  for (const [k, sesler] of Object.entries(TARIF)) { const c = path.join(ana, k); fs.mkdirSync(c, { recursive: true }); for (const [ad, t] of Object.entries(sesler)) t.al.forEach((x, i) => yaz(path.join(c, `${ad}_${i + 1}.wav`), kur(x, t))); }
}
