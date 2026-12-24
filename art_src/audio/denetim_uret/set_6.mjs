// set_6: savaş denetiminden çıkan düzeltme takımı (24 Aralık 2026). Kredi harcamaz, eldeki kayıtlardan kurulur.
// Çalıştırma: node set_6.mjs [çıkış klasörü]   -> varsayılan ../setler/set_6. Katmanın yazılışı ../kirilma_uret/agir.mjs başında.
// savurma, isabet, hazirlik, inis, cakis: bugünkü kodla T tuşunda çalar. isabet_son, olum, parry, dash: kod değişikliği ister, o zamana kadar susar.
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { kur, yaz } from "../kirilma_uret/agir.mjs";
const KOK = path.dirname(fileURLToPath(import.meta.url)), S4 = path.join(KOK, "../setler/set_4");
export const TARIF = {
  // Takım 2'nin beğenilen savurması, 2,5 dB açık; 4 ve 5 yalnız havadaki vuruşa çeşit
  savurma: { L: -21.5, T: -8, m: 260, son: 20, al: [
    [["savurma_1", 0, 230, { d: 0 }]], [["savurma_2", 0, 210, { d: 0 }]], [["savurma_3", 0, 255, { d: 0, hiz: 0.93 }]],
    [["savurma_1", 0, 220, { d: 0, hiz: 1.09 }]], [["savurma_3", 0, 240, { d: 0, hiz: 1.04 }]]] },
  // Üstte beğenilen kısa örs çınlaması, altında düşmanın gövdesi: kuru kemik çatırtısı, tok ağırlık, dökülen kül. Altısının gövdesi ayrı kayıt
  isabet: { L: -15, T: -3, m: 260, son: 90, al: [
    [["isabet_1", 0, 150, { d: -1, hiz: 0.9 }], ["teker_3", 520, 80, { d: -2, sonus: 28, ust: 4500 }], ["bez_1", 690, 80, { d: -3, alt: 110 }], ["dik_tas_3", 475, 70, { d: -3, alt: 110, ust: 1200, hiz: 1.12 }], ["govde_kaynak_2_dokulme", 760, 200, { d: -8, g: 25, alt: 1200, sonus: 90 }]],
    [["isabet_2", 0, 140, { d: 0, hiz: 0.96 }], ["2_isabet_B", 36, 120, { d: -4, sonus: 35, ust: 4000 }], ["dik_tas_3", 635, 70, { d: -3, alt: 110, ust: 1200 }], ["5_yere_cakis_C", 90, 200, { d: -10, g: 30, sonus: 90 }]],
    [["isabet_3", 0, 140, { d: 0, hiz: 0.94 }], ["direk_1", 1179, 70, { d: 0, sonus: 28, ust: 4500 }], ["dik_tas_3", 475, 70, { d: -2, alt: 110, ust: 1200 }], ["govde_kaynak_2_dokulme", 420, 190, { d: -11, g: 25, alt: 1200, sonus: 80 }]],
    [["isabet_1", 0, 140, { d: -1, hiz: 1.05 }], ["teker_1", 775, 90, { d: -4, sonus: 28, ust: 4500 }], ["dik_tas_3", 685, 60, { d: -3, alt: 110, ust: 1200, hiz: 0.9 }], ["perde_1", 1660, 200, { d: -5, g: 30, sonus: 90 }]],
    [["isabet_2", 0, 140, { d: -1, hiz: 1.06 }], ["5_yere_cakis_C", 36, 110, { d: -4, sonus: 32, ust: 4000 }], ["dik_tas_3", 685, 60, { d: -5, alt: 110, ust: 1200 }], ["2_isabet_B", 120, 200, { d: -5, g: 25, alt: 1200, sonus: 90 }]],
    [["isabet_3", 0, 140, { d: -1, hiz: 0.86 }], ["direk_1", 1179, 70, { d: -1, sonus: 28, ust: 4500 }], ["yer_kaynak_1", 316, 70, { d: -4, alt: 110, ust: 900, sonus: 30 }], ["perde_1", 1600, 200, { d: -6, g: 30, sonus: 90 }]]] },
  // Kombonun üçüncüsü: çınlama daha kalın, gövde kırılır
  isabet_son: { L: -13, T: -2.5, m: 380, son: 140, al: [
    [["isabet_1", 0, 156, { d: 0, hiz: 0.84 }], ["teker_3", 473, 140, { d: -2, sonus: 45, ust: 5000 }], ["dik_tas_3", 475, 90, { d: -1, alt: 90, ust: 1200, hiz: 0.9 }], ["yer_kaynak_1", 480, 80, { d: -5, alt: 90, ust: 900, sonus: 35 }], ["2_isabet_B", 60, 260, { d: -8, g: 45, alt: 900, sonus: 120 }]],
    [["isabet_3", 0, 148, { d: 0, hiz: 0.8 }], ["direk_1", 1179, 110, { d: -1, sonus: 40, ust: 4500 }], ["yer_kaynak_1", 316, 80, { d: -3, alt: 90, ust: 900, sonus: 35 }], ["5_yere_cakis_C", 80, 280, { d: -8, g: 45, sonus: 120 }]],
    [["isabet_2", 0, 156, { d: 0, hiz: 0.82 }], ["teker_1", 775, 130, { d: -1, sonus: 42, ust: 4500 }], ["dik_tas_2", 743, 110, { d: -2, alt: 90, ust: 700, sonus: 40 }], ["perde_1", 1560, 280, { d: -8, g: 45, sonus: 120 }]]] },
  // Öldüren vuruş: çatırtı ikiye bölünür (0 ve 55 ms), kül boşalır; ardından gelen dusman_kul'a bağlanır
  olum: { L: -12.5, T: -2.5, m: 520, son: 260, al: [
    [["isabet_1", 0, 156, { d: -3, hiz: 0.8 }], ["teker_3", 473, 160, { d: 0, sonus: 45 }], ["direk_1", 1179, 90, { d: -4, g: 55, sonus: 30, ust: 5000 }], ["dik_tas_3", 635, 90, { d: -1, alt: 80, ust: 1200, hiz: 0.85 }], ["yer_kaynak_1", 480, 90, { d: -4, alt: 80, ust: 900, sonus: 40 }], ["govde_kaynak_2_dokulme", 420, 430, { d: -9, g: 70, gir: 25, alt: 700, sonus: 190 }]],
    [["isabet_3", 0, 148, { d: -3, hiz: 0.76 }], ["teker_1", 775, 150, { d: 0, sonus: 45 }], ["teker_3", 520, 90, { d: -4, g: 60, sonus: 30, ust: 5000 }], ["yer_kaynak_1", 316, 90, { d: -3, alt: 80, ust: 900, sonus: 40 }], ["govde_kaynak_2_dokulme", 700, 430, { d: -8, g: 70, gir: 25, alt: 700, sonus: 190 }]]] },
  // Demir demire: iki kılıç kaydı 9 ms arayla değer, çınlama donmanın 0,18 sn'sini doldurur. Pes gövde yok (eskisi davula benziyordu)
  parry: { L: -13, T: -2, m: 420, son: 160, al: [
    [["govde_kaynak_3_darbe", 324, 60, { d: 0, alt: 300 }], ["4_agir_inis_C", 34, 380, { d: -3, alt: 350, ust: 4200 }], ["2_isabet_C", 214, 300, { d: -6, g: 9, alt: 350 }], ["isabet_1", 0, 156, { d: -1, hiz: 0.7, g: 9 }]],
    [["govde_kaynak_3_darbe", 659, 60, { d: 0, alt: 300 }], ["4_agir_inis_C", 34, 380, { d: -3, alt: 350, ust: 4200, hiz: 1.08 }], ["2_isabet_C", 329, 200, { d: -6, g: 11, alt: 350 }], ["isabet_2", 0, 156, { d: -1, hiz: 0.66, g: 11 }]],
    [["govde_kaynak_3_darbe", 859, 60, { d: 0, alt: 300 }], ["4_agir_inis_C", 34, 380, { d: -3, alt: 350, ust: 4200, hiz: 0.93 }], ["2_isabet_C", 214, 300, { d: -6, g: 8, alt: 350, hiz: 0.94 }], ["isabet_3", 0, 148, { d: -1, hiz: 0.74, g: 8 }]]] },
  // Dash: ayak toprağı iter, önlük ve hava geçer; 0,16 sn'lik harekette tepe 45 ms'de
  dash: { L: -21.5, T: -8, m: 260, son: 90, al: [
    [["savurma_3", 0, 255, { d: 0, hiz: 0.72 }], ["bez_1", 615, 200, { d: -4, gir: 15 }], ["5_yere_cakis_C", 100, 130, { d: -7, ust: 4000, sonus: 50 }]],
    [["savurma_1", 0, 230, { d: 0, hiz: 0.7 }], ["bez_1", 775, 200, { d: -4, gir: 15 }], ["2_isabet_B", 90, 130, { d: -8, ust: 4000, sonus: 50 }]],
    [["savurma_3", 0, 255, { d: 0, hiz: 0.78 }], ["bez_1", 640, 200, { d: -5, gir: 15 }], ["perde_1", 1700, 130, { d: -7, ust: 4000, sonus: 50 }]]] },
};
const cikis = process.argv[2] ?? path.join(KOK, "../setler/set_6"); fs.mkdirSync(cikis, { recursive: true });
for (const [ad, t] of Object.entries(TARIF)) t.al.forEach((c, i) => yaz(path.join(cikis, `${ad}_${i + 1}.wav`), kur(c, t)));
for (const f of ["hazirlik", "inis_1", "inis_2", "cakis_1", "cakis_2"]) fs.copyFileSync(path.join(S4, f + ".wav"), path.join(cikis, f + ".wav"));   // beğenilen hâliyle
