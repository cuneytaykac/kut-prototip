// Koşu adımı, dördüncü hâl: toprak adımı BÜTÜN alınır (24 Aralık; kullanıcı: "ses toprakta yürüyor hissiyatı neden vermiyor, tahtada tahta biraz olmuş"). Kredi harcamaz, kayıtlar adim_3.mjs'inkiler.
// Çalıştırma: node adim_4.mjs [çıkış klasörü]   -> varsayılan ../setler/adim_d. Dosya düzeni adim_a ile aynı. Katmanın yazılışı ../kirilma_uret/agir.mjs başında.
// Neden: adim_3 (C) toprağın hışırtısını 100 ms'de kesip söndürüyor, üstüne kayıttaki en sert vuruşu koyuyordu; enerjisi 20 ms'de bitiyor, tahtanınki gibi tek vuruş kalıyordu.
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { oku } from "../kirilma_uret/nesne.mjs"; import { bant } from "../denetim_uret/olc_parry.mjs"; import { kur, yaz } from "../kirilma_uret/agir.mjs"; import { TARIF as C } from "./adim_3.mjs";
const KOK = path.dirname(fileURLToPath(import.meta.url)), HAM = oku(path.join(KOK, "ham_wav/kul_toprak_2.wav")), tepe = s => 20 * Math.log10(s.reduce((m, x) => Math.max(m, Math.abs(x)), 1e-9));
// Kayıttaki sekiz adım: ağırlığın indiği an (ms), ezilme ondan kaç ms önce başlıyor, alt süzgeç (Hz), eklenen ağırlığın düzeyi (kendi ağırlığı yetene eklenmez), sönme (taneleri ikinci basış gibi öne çıkanda)
const ADIM = [[1195, 30, 90, -10], [2389, 26, 90, -13], [3014, 30, 110, 0, 210], [2078, 28, 130], [3963, 32, 80, -12], [1488, 26, 170], [3642, 34, 70, -9], [2732, 34, 70, -9]], BOY = 232, KESIM = 4500, TIZ = -9;
// Yumuşak ağırlık: aynı kayıtta ayağın düz indiği üç an, yalnız 350 Hz altı, tıksız
const AGIRLIK = [3326, 1769, 4303];
function toprak([t, once, alt, agir, sonus], i) {
  const a = t - once, p = HAM.slice(a * 44.1 | 0, (a + BOY) * 44.1 | 0), kalin = tepe(bant(p, KESIM, false)), ince = tepe(bant(p, KESIM, true));
  return [["kul_toprak_2", a, BOY, { d: 0, alt, ust: KESIM, gir: 8, cik: 90, sonus }], ["kul_toprak_2", a, BOY, { d: ince - kalin + TIZ, alt: KESIM, gir: 8, cik: 90, sonus }],
    ...(agir ? [["kul_toprak_2", AGIRLIK[i % 3], 60, { d: agir, g: once - 12, alt: 80, ust: 350, gir: 6, cik: 30 }]] : [])];
}
export const TARIF = { adim: { L: -34, T: -21, m: 240, son: 40, al: ADIM.map(toprak) }, adim_tahta: C.adim_tahta };   // tahta C'ninkinin aynısı
if (path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) { const c = process.argv[2] ?? path.join(KOK, "../setler/adim_d"); fs.mkdirSync(c, { recursive: true }); for (const [ad, t] of Object.entries(TARIF)) t.al.forEach((x, i) => yaz(path.join(c, `${ad}_${i + 1}.wav`), kur(x, t))); }
