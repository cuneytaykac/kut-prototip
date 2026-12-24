// Domuzun demir yüzü parry'nin donması bitince (180 ms) kırılır. catlama: ilk karede. dokulme: aynı anda başlatılır, parçalar yere değene kadar (360 ms) dosyanın içinde susar.
// Çalıştırma: node domuz_yuz.mjs [çıkış klasörü]   -> varsayılan ../setler/set_6. Kurmak kredi harcamaz. Katmanın yazılışı ../kirilma_uret/agir.mjs başında.
// Kayıtlar: ../ham_darbe/demir_yuz_*.mp3, buradaki ham_wav onların WAV'ı. 24 Aralık 2026, eleven_text_to_sound_v3, 2 sn, prompt_influence 0.6, loop kapalı, akış LWSlsFHFokus1wbBpE4F; liste 33 kredi
//   demir_yuz_catlama_1 (GvAksldwSpyWxPTB75zm): Thick cast iron mask cracking apart, brittle iron snap, heavy iron pieces splitting off one after another, no ringing, close-mic, dry
//   demir_yuz_catlama_2 (38iwNfv02OdZLEdrx87b): Old rusted iron plate breaking into chunks, crunchy brittle metal fracture, jagged pieces tearing loose, dull and short, close-mic, dry
//   demir_yuz_dokulme_1 (Dua6USMxfeIkjX7qUDzu): Small jagged iron shards raining onto packed dirt, separate dull metal clinks bouncing once and settling, close-mic, dry   -> yalnız iki ince tık verdi
// Üretimden önceki kredisiz hâl, tarifiyle: ../setler/yedek_set_6_domuz_yuz_kredisiz
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { kur, yaz } from "../kirilma_uret/agir.mjs";
const KOK = path.dirname(fileURLToPath(import.meta.url));
// Yere düşen parçalar. 0-2 iri: kırılma kayıtlarının sonunda düşen tok parçalar; 3-4 ince: dökülme kaydı; 5-6 orta: eski zırh plakası tıkları
const TIK = [["demir_yuz_catlama_2", 1184, 80], ["demir_yuz_catlama_2", 1016, 80], ["demir_yuz_catlama_1", 957, 60], ["demir_yuz_dokulme_1", 276, 60], ["demir_yuz_dokulme_1", 1201, 36], ["govde_kaynak_3_darbe", 657, 40], ["govde_kaynak_3_darbe", 1036, 40]];
// [an ms, tık, dB, hız]. Anlar iron_shards.gd'den: 14 parça ilk kez 360-700 ms'de (ortası 520) yere değer, sekenler 580-1020 ms'de bir daha
const yagmur = l => l.map(([g, t, d, hiz]) => [...TIK[t], { d, g, hiz, alt: 350, sonus: 45 }]);
export const TARIF = {
  // Kalın dökme demir: tek vuruş değil, 0-200 ms arasında art arda yarılır; parry'den bununla ayrılır. Kısa ve kör, uzun çınlama yok (o parry'nin). cakis yalnız 150-600 Hz gövde verir
  domuz_yuz_catlama: { L: -13.5, T: -3, m: 420, son: 160, al: [
    [["demir_yuz_catlama_1", 701, 110, { d: 0, hiz: 0.72, alt: 170 }], ["cakis_1", 0, 150, { d: -5, alt: 220, ust: 600, sonus: 90 }], ["demir_yuz_catlama_2", 538, 100, { d: -3, g: 74, hiz: 0.8, alt: 170 }], ["demir_yuz_catlama_1", 957, 60, { d: -2, g: 142, hiz: 0.7, alt: 170 }], ["demir_yuz_catlama_2", 1184, 80, { d: -5, g: 206, hiz: 0.85, alt: 170 }], ["govde_kaynak_2_dokulme", 478, 280, { d: -9, g: 40, alt: 250, ust: 4500, hiz: 0.75, sonus: 220, gir: 15, cik: 120 }]],
    [["demir_yuz_catlama_2", 541, 110, { d: 0, hiz: 0.62, alt: 170 }], ["cakis_2", 0, 150, { d: -7, alt: 220, ust: 600, sonus: 70 }], ["demir_yuz_catlama_1", 698, 90, { d: -1, g: 52, hiz: 0.85, alt: 170 }], ["demir_yuz_catlama_2", 1184, 80, { d: -4, g: 128, hiz: 0.7, alt: 170 }], ["demir_yuz_catlama_1", 957, 60, { d: -5, g: 190, hiz: 0.9, alt: 170 }], ["govde_kaynak_2_dokulme", 675, 280, { d: -9, g: 40, alt: 250, ust: 4500, hiz: 0.7, sonus: 220, gir: 15, cik: 120 }]],
    [["demir_yuz_catlama_1", 963, 60, { d: -1, hiz: 0.55, alt: 170 }], ["demir_yuz_catlama_1", 700, 110, { d: 0, g: 30, hiz: 0.58, alt: 170 }], ["cakis_1", 0, 150, { d: -6, g: 34, alt: 220, ust: 600, sonus: 80, hiz: 1.2 }], ["demir_yuz_catlama_2", 538, 90, { d: -4, g: 124, hiz: 0.95, alt: 170 }], ["demir_yuz_catlama_2", 1016, 80, { d: -5, g: 204, hiz: 0.8, alt: 170 }], ["govde_kaynak_2_dokulme", 835, 280, { d: -10, g: 50, alt: 250, ust: 4500, hiz: 0.72, sonus: 220, gir: 15, cik: 120 }]]] },
  // İriler tok, ufaklar ince; aynı kayıt art arda gelmez
  domuz_yuz_dokulme: { L: -20, T: -7, m: 1120, son: 150, al: [
    [...yagmur([[362, 0, -1, 1.0], [398, 3, -5, 0.8], [447, 2, 0, 0.8], [476, 4, -5, 0.75], [512, 1, -1, 1.15], [548, 5, -5, 1.2], [573, 3, -6, 1.0], [627, 0, -3, 1.25], [688, 6, -6, 1.3], [742, 1, -7, 1.35], [803, 3, -9, 1.15], [871, 2, -12, 1.3], [968, 4, -13, 0.95]]), ["govde_kaynak_2_dokulme", 820, 420, { d: -15, g: 370, alt: 250, ust: 5000, gir: 60, cik: 250, hiz: 0.8 }]],
    [...yagmur([[371, 2, -1, 0.9], [421, 1, 0, 0.95], [455, 4, -4, 0.7], [499, 0, -1, 1.1], [527, 3, -5, 0.9], [591, 6, -4, 0.95], [610, 3, -6, 1.1], [664, 1, -2, 1.2], [701, 5, -7, 1.3], [779, 0, -7, 1.4], [838, 4, -9, 0.9], [925, 2, -13, 1.4], [1008, 3, -14, 1.25]]), ["govde_kaynak_2_dokulme", 1000, 380, { d: -15, g: 380, alt: 250, ust: 5000, gir: 60, cik: 230, hiz: 0.8 }]]] },
};
const cikis = process.argv[2] ?? path.join(KOK, "../setler/set_6"); fs.mkdirSync(cikis, { recursive: true });
for (const [ad, t] of Object.entries(TARIF)) t.al.forEach((c, i) => yaz(path.join(cikis, `${ad}_${i + 1}.wav`), kur(c, t)));
