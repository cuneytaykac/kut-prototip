// Düşmanın darbe sesleri: isabetle aynı anda çalar, çınlamayı örtmez, altını doldurur. Kurmak kredi harcamaz.
// Çalıştırma: node darbe.mjs [çıkış klasörü]   -> varsayılan ../setler/set_6. Katmanın yazılışı ../kirilma_uret/agir.mjs başında.
// Baştaki 12 ms bilerek boş (g: 12): önce kılıç değer, sonra düşman karşılık verir. Kod ayrıca geciktirmez.
// Kayıtlar: ../ham_darbe/*.mp3, buradaki ham_wav onların WAV'ı. 24 Aralık 2026, eleven_text_to_sound_v3, 2 sn, prompt_influence 0.6, loop kapalı, akış LWSlsFHFokus1wbBpE4F; liste 44, sayaçtan 12 kredi
//   kemik_1 (rXrdjRqNkyvE0ooiuut9): Heavy blows breaking dry old bones one after another, dull hollow bone cracks, bone crumbs and ash falling, close-mic, dry
//   kemik_2 (xTZ8ssGnbXqXYiDraa1E): Brittle skeleton in stiff old leather armor struck hard, deep hollow ribcage crunch, dry bones knocking together, short dusty puff of ash, close-mic, dry
//   kemik_3 (4LCm1HOa6d0BuXInKuvG): Blunt chops into thick dry bone, separate short knocks with a low woody crunch, burst of dry powder after each hit, close-mic, dry
//   domuz_kaynak_1 (hT0Fdq2fZqSkU7UYKFJt): Hard blows on the thick bristly hide of a huge boar wearing an iron face plate, dull dry body thud, iron plate clanking, one short low grunt, close-mic, dry
// Gövdeye eski kayıtlar da girer: dik_tas_2, dik_tas_3, bez_1, govde_kaynak_3_darbe (../kirilma_uret/ham_wav).
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { kur, yaz } from "../kirilma_uret/agir.mjs";
const KOK = path.dirname(fileURLToPath(import.meta.url));
export const TARIF = {
  // Kuru kemik: altta tok gövde (dik_tas, bez, kemik_3), 60-90 ms sonra, kılıç sönerken, kemik çatırtısı (kemik_1), sonda dökülen kül (kemik_2). 2,8 kHz üstü kısık: orası kılıcın
  darbe_kormos: { L: -21, T: -9, m: 270, son: 80, al: [
    [["dik_tas_3", 635, 90, { d: 0, g: 12, alt: 120, ust: 420, sonus: 140 }], ["kemik_3", 1221, 90, { d: -4, g: 12, alt: 110, hiz: 0.7 }], ["kemik_1", 658, 60, { d: -6, g: 16, ust: 2400 }], ["kemik_1", 756, 60, { d: -4, g: 74, ust: 2600 }], ["kemik_2", 640, 170, { d: -11, g: 76, ust: 2800, sonus: -160, gir: 15, cik: 70 }]],
    [["bez_1", 690, 110, { d: 0, g: 12, alt: 120, ust: 450, sonus: 140 }], ["kemik_1", 1118, 80, { d: -4, g: 14, ust: 2400, hiz: 0.75 }], ["kemik_3", 1221, 90, { d: -4, g: 62, alt: 110, hiz: 0.9 }], ["kemik_1", 1130, 90, { d: -6, g: 78, ust: 2800 }], ["kemik_2", 600, 170, { d: -13, g: 90, ust: 2400, sonus: -160, gir: 15, cik: 70 }]],
    [["dik_tas_3", 475, 90, { d: 0, g: 12, alt: 120, ust: 420, sonus: 140, hiz: 0.9 }], ["kemik_1", 756, 60, { d: -4, g: 12, ust: 2200, hiz: 0.6 }], ["kemik_1", 658, 70, { d: -5, g: 88, ust: 2600, hiz: 0.8 }], ["kemik_1", 1180, 150, { d: -10, g: 70, ust: 2800, sonus: -160, gir: 15, cik: 60 }]],
    [["bez_1", 640, 110, { d: 0, g: 12, alt: 120, ust: 450, sonus: 140, hiz: 0.9 }], ["kemik_2", 598, 80, { d: -5, g: 12, ust: 2000, hiz: 0.5, sonus: 60 }], ["kemik_3", 1221, 90, { d: -5, g: 14, alt: 110, hiz: 0.8 }], ["kemik_1", 1076, 110, { d: -4, g: 64, ust: 2600, hiz: 1.1 }], ["kemik_1", 1150, 150, { d: -10, g: 80, ust: 2800, sonus: -160, gir: 15, cik: 60 }]],
    [["dik_tas_2", 743, 90, { d: 0, g: 12, alt: 120, ust: 420, sonus: 120, hiz: 1.1 }], ["kemik_1", 1080, 120, { d: -3, g: 14, ust: 2300, hiz: 0.85 }], ["kemik_3", 1221, 90, { d: -4, g: 58, alt: 110, hiz: 0.8 }], ["kemik_1", 860, 60, { d: -6, g: 92, ust: 2800 }], ["kemik_2", 660, 150, { d: -11, g: 84, ust: 2800, sonus: -160, gir: 15, cik: 60 }]]] },
  // Kalın deri ve altındaki gövde (domuz_kaynak_1), demir yüzün kısa tıkırtısı (govde_kaynak_3_darbe), kılların sürtünmesi (bez_1). Homurtu kayıtta çıkmadı
  darbe_domuz: { L: -20.5, T: -8.5, m: 270, son: 80, al: [
    [["domuz_kaynak_1", 826, 150, { d: 0, g: 12, alt: 90, ust: 900, sonus: -400 }], ["govde_kaynak_3_darbe", 175, 130, { d: -4, g: 40, alt: 300, ust: 2200, sonus: -200 }], ["bez_1", 720, 160, { d: -9, g: 60, sonus: -160, cik: 70 }]],
    [["domuz_kaynak_1", 852, 130, { d: 0, g: 12, alt: 90, ust: 800, hiz: 0.8 }], ["dik_tas_3", 475, 90, { d: -1, g: 12, alt: 100, ust: 420, sonus: 150 }], ["bez_1", 640, 170, { d: -7, g: 56, sonus: -160, cik: 70 }], ["govde_kaynak_3_darbe", 660, 70, { d: -8, g: 70, ust: 2200, hiz: 0.8 }]],
    [["domuz_kaynak_1", 826, 150, { d: 0, g: 12, alt: 90, ust: 1000, hiz: 1.15, sonus: -300 }], ["bez_1", 690, 110, { d: 0, g: 14, alt: 110, ust: 450, hiz: 0.8, sonus: 150 }], ["govde_kaynak_3_darbe", 380, 100, { d: -4, g: 64, alt: 200, ust: 2400, sonus: -200 }], ["bez_1", 740, 150, { d: -10, g: 80, sonus: -160, cik: 70 }]],
    [["dik_tas_2", 743, 130, { d: 0, g: 12, alt: 100, ust: 500, sonus: 110 }], ["domuz_kaynak_1", 868, 100, { d: 0, g: 14, alt: 90, ust: 1000 }], ["govde_kaynak_3_darbe", 860, 60, { d: -7, g: 44, ust: 2600 }], ["bez_1", 740, 150, { d: -10, g: 70, sonus: -160, cik: 70 }]]] },
};
const cikis = process.argv[2] ?? path.join(KOK, "../setler/set_6"); fs.mkdirSync(cikis, { recursive: true });
for (const [ad, t] of Object.entries(TARIF)) t.al.forEach((c, i) => yaz(path.join(cikis, `${ad}_${i + 1}.wav`), kur(c, t)));
