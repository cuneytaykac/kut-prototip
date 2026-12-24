// Koşu adımı, üçüncü hâl: gerçek koşu kayıtlarından (24 Aralık; kullanıcı: "alakasız bir sesti, bu zemine uygun bir ses ürettir"). Kurmak kredi harcamaz; kayıtlar ../ham_adim.
// Çalıştırma: node adim_3.mjs [çıkış klasörü]   -> varsayılan ../setler/adim_c. Dosya düzeni adim_a ile aynı. Katmanın yazılışı ../kirilma_uret/agir.mjs başında.
// Kayıtlar (eleven_text_to_sound_v3, 5 sn, istem etkisi 0,6, döngü kapalı):
//   kul_toprak_1  Light quick running footsteps of soft leather boots on dry packed earth covered with fine ash, each step one small dull dry thud with a faint puff of loose dirt, evenly separated steps, close-mic, dry
//   kul_toprak_2  Young light runner in soft leather boots on dry dusty ground with sparse brittle dry grass, each footstep one short dry dirt scuff with a tiny crunch, light and quick, evenly separated steps, close-mic, dry
//   eski_tahta_1  Light quick running footsteps of soft leather boots on old dry wooden bridge planks, each step one small dull hollow wooden thud, evenly separated steps, no creaking, close-mic, dry
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { kur, yaz } from "../kirilma_uret/agir.mjs";
const KOK = path.dirname(fileURLToPath(import.meta.url));
// Basış: birinci kayıttaki sekiz güçlü adım, hepsi ayrı. Ezilme: ikinci kayıttaki sekiz adımın kuru toprağı ve otu, basışla aynı anda
const BAS = [2302, 3644, 1331, 2648, 702, 401, 2976, 1022], EZ = [2375, 3002, 2064, 3949, 1474, 2718, 3628, 1181];
const toprak = i => [["kul_toprak_1", BAS[i], 70, { d: 0, alt: 130, gir: 2, sonus: 45 }], ["kul_toprak_2", EZ[i], 115, { d: -3, alt: 350, ust: 4500, gir: 5, cik: 50, sonus: 110 }]];
// Tahta: kayıttaki dört adım, 65 Hz gümbürtüsü kesik, kuyruğu kısa
const tahta = t => [["eski_tahta_1", t, 105, { d: 0, alt: 160, gir: 2, cik: 60, sonus: 60 }]];
export const TARIF = { adim: { L: -34, T: -21, m: 120, son: 30, al: [...BAS.keys()].map(toprak) }, adim_tahta: { L: -34, T: -21, m: 105, son: 40, al: [419, 894, 1389, 2402].map(tahta) } };
if (path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) { const c = process.argv[2] ?? path.join(KOK, "../setler/adim_c"); fs.mkdirSync(c, { recursive: true }); for (const [ad, t] of Object.entries(TARIF)) t.al.forEach((x, i) => yaz(path.join(c, `${ad}_${i + 1}.wav`), kur(x, t))); }
