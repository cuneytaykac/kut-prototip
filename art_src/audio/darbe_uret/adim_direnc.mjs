// Koşunun adımı ve kalkmış baltaya vuruş. Çalıştırma: node adim_direnc.mjs [çıkış klasörü]   -> varsayılan ../setler/set_6. Kredi harcamaz, eldeki kayıtlardan kurulur.
// Katmanın yazılışı ../kirilma_uret/agir.mjs başında.
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { kur, yaz } from "../kirilma_uret/agir.mjs";
const KOK = path.dirname(fileURLToPath(import.meta.url));
export const TARIF = {
  // Kuru toprakta deri çizme: topuk (bez_1, yer_kaynak_1), altında ezilen kuru ot (ot_kaynak_1), 40-60 ms sonra ayak ucu. 1 ve 3 sağ ayak (tok), 2 ve 4 sol ayak (biraz ince, ucu erken)
  adim: { L: -30, T: -20, m: 170, son: 70, al: [
    [["bez_1", 684, 80, { d: 0, alt: 130, hiz: 0.75, gir: 6 }], ["yer_kaynak_1", 317, 60, { d: -7, alt: 140, ust: 900, sonus: 50, gir: 3 }], ["ot_kaynak_1", 880, 130, { d: -2, ust: 5000, sonus: 110, gir: 6 }], ["ot_kaynak_1", 1003, 90, { d: -7, g: 62, ust: 4500, gir: 8 }]],
    [["bez_1", 684, 70, { d: 0, alt: 150, hiz: 0.92, gir: 5 }], ["yer_kaynak_1", 477, 55, { d: -9, alt: 150, ust: 1200, sonus: 50, gir: 3 }], ["ot_kaynak_1", 872, 130, { d: -1, ust: 5500, sonus: 100, gir: 6, hiz: 1.1 }], ["ot_kaynak_1", 1005, 90, { d: -6, g: 46, ust: 5000, hiz: 1.15, gir: 8 }]],
    [["bez_1", 680, 85, { d: 0, alt: 130, hiz: 0.72, gir: 6 }], ["yer_kaynak_1", 317, 60, { d: -5, alt: 140, ust: 800, sonus: 45, hiz: 1.05, gir: 3 }], ["ot_kaynak_1", 996, 130, { d: -7, ust: 4500, sonus: 110, hiz: 0.85, gir: 6 }], ["ot_kaynak_1", 890, 80, { d: -8, g: 70, ust: 4500, hiz: 1.2, gir: 8 }]],
    [["bez_1", 792, 80, { d: 0, alt: 190, hiz: 1.15, gir: 5 }], ["yer_kaynak_1", 477, 55, { d: -10, alt: 170, ust: 1300, sonus: 50, hiz: 1.25, gir: 3 }], ["ot_kaynak_1", 888, 130, { d: 0, ust: 5500, sonus: 95, hiz: 1.0, gir: 6 }], ["ot_kaynak_1", 1008, 80, { d: -6, g: 52, ust: 5000, gir: 8 }]]] },
  // Değdi ama durmadı: zırha çarpan kılıcın boğuk toku (govde_kaynak_3_darbe, domuz_kaynak_1), tutulmuş kısa demir dokunuşu (demir_yuz_catlama_2), 2,6 kHz üstü kesik; 40 ms sonra ağzın zırhta kayışı (3_agir_hazirlik_A): vuruş bitmez, sürer. bez_1 ve 2_isabet_B kullanılmaz, can_gitti onlardan
  darbe_kormos_direnc: { L: -15.5, T: -4, m: 200, son: 80, al: [
    [["govde_kaynak_3_darbe", 176, 70, { d: 0, alt: 150, ust: 1500, hiz: 0.85 }], ["domuz_kaynak_1", 832, 90, { d: -2, alt: 150, ust: 1200, sonus: 60 }], ["demir_yuz_catlama_2", 1018, 90, { d: -2, alt: 600, ust: 2600, hiz: 0.8, sonus: 45 }], ["3_agir_hazirlik_A", 370, 140, { d: -5, g: 42, alt: 350, ust: 2200, gir: 12, cik: 60 }]],
    [["domuz_kaynak_1", 832, 90, { d: 0, alt: 150, ust: 1300, sonus: 60, hiz: 0.9 }], ["govde_kaynak_3_darbe", 657, 50, { d: -2, alt: 200, ust: 1700, hiz: 0.5, sonus: 40 }], ["demir_yuz_catlama_2", 1186, 90, { d: -2, alt: 600, ust: 2600, hiz: 0.75, sonus: 45 }], ["dik_tas_3", 475, 70, { d: -5, alt: 150, ust: 700, sonus: 80 }], ["3_agir_hazirlik_A", 300, 150, { d: -5, g: 48, alt: 350, ust: 2200, gir: 12, cik: 60, hiz: 1.15 }]],
    [["govde_kaynak_3_darbe", 324, 50, { d: 0, alt: 180, ust: 1700, hiz: 0.45, sonus: 45 }], ["domuz_kaynak_1", 850, 80, { d: -1, alt: 150, ust: 1100, sonus: 60, hiz: 1.1 }], ["demir_yuz_catlama_2", 1018, 90, { d: -1, alt: 600, ust: 2600, hiz: 0.65, sonus: 45 }], ["3_agir_hazirlik_A", 390, 130, { d: -5, g: 38, alt: 350, ust: 2200, gir: 12, cik: 60, hiz: 0.9 }]]] },
};
const cikis = process.argv[2] ?? path.join(KOK, "../setler/set_6"); fs.mkdirSync(cikis, { recursive: true });
for (const [ad, t] of Object.entries(TARIF)) t.al.forEach((c, i) => yaz(path.join(cikis, `${ad}_${i + 1}.wav`), kur(c, t)));
