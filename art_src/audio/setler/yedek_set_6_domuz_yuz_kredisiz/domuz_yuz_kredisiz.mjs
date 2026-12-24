// ÜRETİMDEN ÖNCEKİ, kredisiz hâl (24 Aralık). Bugünkü: ../../darbe_uret/domuz_yuz.mjs
// Domuzun demir yüzü parry'nin donması bitince (180 ms) kırılır. catlama: ilk karede. dokulme: aynı anda başlatılır, parçalar yere değene kadar (360 ms) dosyanın içinde susar.
// Çalıştırma: node domuz_yuz.mjs [çıkış klasörü]   -> varsayılan bu klasör. Kredi harcamaz. Katmanın yazılışı ../kirilma_uret/agir.mjs başında.
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { kur, yaz } from "../../kirilma_uret/agir.mjs";
const KOK = path.dirname(fileURLToPath(import.meta.url));
// Küçük demir parça tıkları: paslı zırh plakaları kaydının ayrı değmeleri
const TIK = [["govde_kaynak_3_darbe", 657, 40], ["govde_kaynak_3_darbe", 857, 36], ["govde_kaynak_3_darbe", 1036, 40], ["govde_kaynak_3_darbe", 324, 34], ["govde_kaynak_3_darbe", 1016, 30], ["2_isabet_C", 214, 60]];
// [an ms, tık, dB, hız]. Anlar iron_shards.gd'den: 14 parça ilk kez 360-700 ms'de (ortası 520) yere değer, sekenler 580-1020 ms'de bir daha
const yagmur = l => l.map(([g, t, d, hiz]) => [...TIK[t], { d, g, hiz, alt: 350, sonus: 45 }]);
export const TARIF = {
  // Kalın dökme demir: tek vuruş değil, 0-190 ms arasında art arda yarılır ve ufalanır; parry'den bununla ayrılır. Kör ve kısa tını, uzun çınlama yok (o parry'nin)
  domuz_yuz_catlama: { L: -13.5, T: -3, m: 420, son: 170, al: [
    [["govde_kaynak_3_darbe", 174, 80, { d: -2, alt: 130, hiz: 0.8 }], ["yassi_tas_2", 328, 50, { d: -5, g: 6, ust: 4000, hiz: 0.5 }], ["govde_kaynak_3_darbe", 657, 60, { d: 0, g: 52, hiz: 0.55 }], ["govde_kaynak_3_darbe", 1036, 60, { d: -1, g: 104, hiz: 0.65 }], ["govde_kaynak_3_darbe", 324, 60, { d: -4, g: 168, hiz: 0.8 }], ["2_isabet_C", 214, 120, { d: -8, g: 52, alt: 200, ust: 2500, hiz: 0.45, sonus: 60 }], ["govde_kaynak_2_dokulme", 478, 330, { d: -1, g: 30, alt: 200, ust: 4500, hiz: 0.75, sonus: 260, gir: 10, cik: 120 }]],
    [["govde_kaynak_3_darbe", 324, 60, { d: -2, hiz: 0.55 }], ["teker_3", 473, 50, { d: -8, g: 4, alt: 150, ust: 3000, hiz: 0.6 }], ["govde_kaynak_3_darbe", 174, 80, { d: 0, g: 40, alt: 140, hiz: 0.9 }], ["govde_kaynak_3_darbe", 857, 60, { d: -1, g: 118, hiz: 0.6 }], ["govde_kaynak_3_darbe", 657, 60, { d: -4, g: 186, hiz: 0.8 }], ["govde_kaynak_2_dokulme", 675, 340, { d: -1, g: 24, alt: 200, ust: 4500, hiz: 0.7, sonus: 260, gir: 10, cik: 120 }]],
    [["govde_kaynak_3_darbe", 657, 70, { d: -1, hiz: 0.45 }], ["yassi_tas_2", 328, 50, { d: -6, g: 34, ust: 4000, hiz: 0.5 }], ["govde_kaynak_3_darbe", 324, 60, { d: -1, g: 70, hiz: 0.65 }], ["govde_kaynak_3_darbe", 174, 80, { d: -2, g: 134, alt: 150, hiz: 1.0 }], ["govde_kaynak_3_darbe", 1036, 60, { d: -5, g: 200, hiz: 0.85 }], ["govde_kaynak_2_dokulme", 835, 330, { d: -1, g: 28, alt: 200, ust: 4500, hiz: 0.72, sonus: 260, gir: 10, cik: 120 }]]] },
  // İriler kalın ve pes (hız 0,7-1), ufaklar ince (1,3-1,8)
  domuz_yuz_dokulme: { L: -20, T: -7, m: 1120, son: 150, al: [
    [...yagmur([[362, 0, -2, 0.8], [398, 3, -4, 1.3], [447, 1, 0, 0.75], [476, 5, -4, 1.0], [512, 2, -2, 0.95], [548, 0, -5, 1.4], [573, 3, -6, 1.6], [627, 1, -2, 0.9], [688, 2, -6, 1.5], [742, 0, -7, 1.0], [803, 1, -9, 1.3], [871, 2, -12, 1.5], [968, 0, -15, 1.7]]), ["govde_kaynak_2_dokulme", 820, 420, { d: -11, g: 370, alt: 250, ust: 5000, gir: 60, cik: 250, hiz: 0.8 }]],
    [...yagmur([[371, 1, -2, 0.85], [421, 2, 0, 0.7], [455, 0, -5, 1.4], [499, 3, -1, 0.95], [527, 1, -4, 1.5], [591, 5, -4, 1.1], [610, 2, -4, 1.2], [664, 0, -2, 0.8], [701, 3, -7, 1.6], [779, 1, -8, 1.1], [838, 0, -10, 1.5], [925, 2, -13, 1.6], [1008, 1, -16, 1.7]]), ["govde_kaynak_2_dokulme", 1000, 380, { d: -11, g: 380, alt: 250, ust: 5000, gir: 60, cik: 230, hiz: 0.8 }]]] },
};
const cikis = process.argv[2] ?? KOK; fs.mkdirSync(cikis, { recursive: true });
for (const [ad, t] of Object.entries(TARIF)) t.al.forEach((c, i) => yaz(path.join(cikis, `${ad}_${i + 1}.wav`), kur(c, t)));
