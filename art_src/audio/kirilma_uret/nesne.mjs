// Nesne nesne kırılma sesleri (kirilma_4). Az işlem: kayıt olduğu gibi alınır; yalnız baş boşluğu atılır, kuyruk söndürülür, düzey ayarlanır. Kredi harcamaz.
// Çalıştırma: node nesne.mjs [klasör] [ad süzgeci]   -> ../setler/kirilma_4      Kaydı henüz olmayan ses atlanır, adı yazılır.
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url";
const KOK = path.dirname(fileURLToPath(import.meta.url)), CIKIS = process.argv[2] || path.join(KOK, "..", "setler", "kirilma_4"), SUZGEC = process.argv[3] ?? "", R = 44100;
const ms = x => Math.round(R * x / 1000), dB = x => 10 ** (x / 20);

// ---------- tarif: ad: { L: gürlük hedefi, T: tepe tavanı, m: en uzun (ms), son: söndürme (ms), pes: 180 Hz altına eklenen dB, al: çeşitler }
// Çeşit: "kayıt" (başı kendi bulur) | [kayıt, başlangıç ms, uzunluk ms] | { kat: [[çeşit, ilkine göre tepe dB, gecikme ms], ...] }
// Bir nesnenin sesi yalnız kendi kayıtlarından kurulur. Model bir istemde çoğu kez tek olay verdi (yalnız çıt, yalnız devrilme): ikisi burada art arda dizilir.
// Düzeyler dosyanın içinde: kod hepsini 0 dB çalar, ağır nesne gür duyulur. Gecikmeler, parçaların oyunda yere değdiği ana göre (220-670 ms).
export const TARIF = {
  kir_perde: { L: -12, T: -1.5, m: 1600, son: 400, pes: 7, al: [["perde_1", 228, 1600],
    { kat: [[["perde_2", 688, 1500], -2, 0], [["perde_1", 700, 1250], -2, 10]] }] },                                             // 2: tek tek düşen bloklar + çöken gövde
  kir_iri_tas: { L: -15, T: -2.5, m: 950, son: 250, al: [["iri_tas_1", 451, 950],
    { kat: [[["iri_tas_1", 451, 130], 0, 0], [["iri_tas_2", 480, 700], -7, 190]] },                                              // yarılır, topaklar yuvarlanır
    { kat: [[["iri_tas_1", 493, 60], -1, 0], [["iri_tas_1", 451, 40], 0, 42], [["iri_tas_1", 846, 420], -5, 250], [["iri_tas_2", 648, 260], -10, 560]] }] },
  kir_yassi_tas: { L: -18, T: -4, m: 550, son: 150, al: [["yassi_tas_2", 309, 550],
    { kat: [[["yassi_tas_1", 926, 90], 0, 0], [["yassi_tas_2", 476, 330], -6, 95]] },
    { kat: [[["yassi_tas_2", 338, 80], 0, 0], [["yassi_tas_3", 922, 340], -8, 80]] }] },
  kir_dik_tas: { L: -16, T: -3, m: 850, son: 200, al: [
    { kat: [[["dik_tas_1", 329, 150], 0, 0], [["dik_tas_2", 676, 300], -6, 290]] },                                              // sert çıt, boşluk, devrilen gövde
    { kat: [[["dik_tas_1", 329, 90], 0, 0], [["dik_tas_3", 263, 210], -4, 330]] },
    { kat: [[["dik_tas_1", 329, 60], 0, 0], [["dik_tas_3", 380, 80], -7, 62], [["dik_tas_2", 676, 260], -6, 370]] }] },
  kir_teker: { L: -14.5, T: -2, m: 900, son: 220, pes: 4, al: [
    { kat: [[["teker_2", 502, 850], 0, 0], [["teker_3", 862, 130], -4, 560]] },                                                  // kalas yarılır, göbek düşer
    { kat: [[["teker_3", 426, 160], -3, 0], [["teker_2", 536, 640], 0, 90], [["teker_2", 1306, 170], -5, 520]] },
    { kat: [[["teker_1", 782, 90], -4, 0], [["teker_2", 560, 330], 0, 60], [["teker_2", 830, 430], -3, 330], [["teker_3", 862, 130], -4, 480]] }] },
  kir_direk: { L: -16, T: -3, m: 1100, son: 250, al: [
    { kat: [[["direk_1", 1178, 110], 0, 0], [["bez_1", 566, 420], -13, 40], [["direk_3", 468, 720], -11, 340]] },                // çıt, bez, direk yere devrilir
    { kat: [[["direk_2", 1038, 110], 0, 0], [["bez_1", 640, 380], -13, 70], [["direk_3", 718, 520], -11, 400]] },
    { kat: [[["direk_1", 2074, 110], 0, 0], [["bez_1", 686, 330], -13, 50], [["direk_3", 468, 130], -11, 330], [["direk_3", 718, 400], -12, 520]] }] },
  // Yere düşen tek parça. Taş: önceki işin iki taş kaydı ve dik_tas_3, hepsi öncesinden en az 16 dB ayrık
  parca_tas: { L: -21, T: -6, m: 150, son: 45, al: [["tas_kaynak_1", 742, 90], ["tas_kaynak_2", 382, 95], ["tas_kaynak_1", 938, 100], ["dik_tas_3", 680, 90]] },
  parca_tahta: { L: -21, T: -6, m: 150, son: 45, al: [["parca_tahta_1", 1606, 100], ["parca_tahta_1", 1816, 110], ["parca_tahta_1", 1988, 90], ["parca_tahta_1", 1846, 90]] },
};

// ---------- araçlar
const HAM = {}, yeri = ad => [path.join(KOK, "ham_wav", "nesne", ad + ".wav"), path.join(KOK, "ham_wav", ad + ".wav")].find(f => fs.existsSync(f));
export function oku(f) {
  const b = fs.readFileSync(f); let p = 12, kan = 2, v;
  while (p < b.length) { const k = b.toString("latin1", p, p + 4), n = b.readUInt32LE(p + 4); if (k === "fmt ") kan = b.readUInt16LE(p + 10); if (k === "data") { v = b.subarray(p + 8, Math.min(b.length, p + 8 + n)); break; } p += 8 + n + (n & 1); }
  return Float64Array.from({ length: Math.floor(v.length / 2 / kan) }, (_, i) => { let t = 0; for (let c = 0; c < kan; c++) t += v.readInt16LE((i * kan + c) * 2); return t / kan / 32768; });
}
function biquad(s, b0, b1, b2, a1, a2) { let x1 = 0, x2 = 0, y1 = 0, y2 = 0; return s.map(x => { const y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y; return y; }); }
const tizGecir = (s, f, Q = 0.707) => { const K = Math.tan(Math.PI * f / R), a = 1 + K / Q + K * K; return biquad(s, 1 / a, -2 / a, 1 / a, 2 * (K * K - 1) / a, (1 - K / Q + K * K) / a); };
const pesRaf = (s, f, d) => { const A = 10 ** (d / 40), w = 2 * Math.PI * f / R, c = Math.cos(w), al = Math.sin(w) / Math.SQRT2, k = 2 * Math.sqrt(A) * al, a = A + 1 + (A - 1) * c + k; return biquad(s, A * (A + 1 - (A - 1) * c + k) / a, 2 * A * (A - 1 - (A + 1) * c) / a, A * (A + 1 - (A - 1) * c - k) / a, -2 * (A - 1 + (A + 1) * c) / a, (A + 1 + (A - 1) * c - k) / a); };
export function gurluk(x) {   // en gür 100 ms, kulak ağırlıklı (BS.1770)
  let K = Math.tan(Math.PI * 1681.974450955533 / R), Q = 0.7071752369554196, Vh = dB(3.999843853973347), Vb = Vh ** 0.4996667741545416, a = 1 + K / Q + K * K, s = new Float64Array(x.length + ms(100)); s.set(x);
  s = biquad(s, (Vh + Vb * K / Q + K * K) / a, 2 * (K * K - Vh) / a, (Vh - Vb * K / Q + K * K) / a, 2 * (K * K - 1) / a, (1 - K / Q + K * K) / a);
  K = Math.tan(Math.PI * 38.13547087602444 / R); Q = 0.5003270373238773; a = 1 + K / Q + K * K; s = biquad(s, 1, -2, 1, 2 * (K * K - 1) / a, (1 - K / Q + K * K) / a);
  const n = ms(100); let e = 0; for (let i = 0; i + n <= s.length; i += n >> 2) { let t = 0; for (let j = i; j < i + n; j++) t += s[j] * s[j]; e = Math.max(e, t / n); } return 10 * Math.log10(e || 1e-12);
}
const guc = (s, i, n) => { let t = 0; for (let j = Math.max(0, i); j < i + n && j < s.length; j++) t += s[j] * s[j]; return t; };
// Malzemenin ilk cevabı: en gür 2 ms'nin 20 dB altını ilk aşan an, oradan 1 ms geri
function basi(s) { const n = ms(2); let e = 0; for (let i = 0; i < s.length; i += n >> 1) e = Math.max(e, guc(s, i, n)); for (let i = 0; i < s.length; i += n >> 2) if (guc(s, i, n) > e / 100) return Math.max(0, i - ms(1)); return 0; }
function kes(c, en) {
  if (c.kat) { const l = c.kat.map(([x, d, g]) => [kes(x, en), d, ms(g)]); if (l.some(x => !x[0])) return null; const o = new Float64Array(ms(en)), tp = s => s.reduce((m, x) => Math.max(m, Math.abs(x)), 0), e = tp(l[0][0]); for (const [s, d, g] of l) { const k = dB(d) * e / tp(s); s.forEach((x, i) => { if (i + g < o.length) o[i + g] += x * k; }); } return o; }
  const [ad, t, m = en] = Array.isArray(c) ? c : [c], f = yeri(ad); if (!f) return null;
  const s = HAM[ad] ??= oku(f), b = t === undefined ? basi(s) : ms(t), o = s.slice(b, b + ms(Math.min(m, en))), w = Math.min(ms(60), o.length >> 1);
  for (let i = 0; i < w; i++) o[o.length - 1 - i] *= Math.sin(Math.PI / 2 * i / w) ** 2; for (let i = 0; i < 20; i++) o[i] *= i / 20; return o;   // kesik yeri tıkırdamasın
}
function bitir(s, { L, T, son, pes }) {
  s = tizGecir(s, 40); if (pes) s = pesRaf(s, 180, pes); let e = 0; for (const x of s) e = Math.max(e, Math.abs(x)); let n = s.length; while (n > ms(40) && Math.abs(s[n - 1]) < e * 0.004) n--;   // duyulmayan kuyruk atılır
  s = s.slice(0, n); const c = Math.min(ms(son), n >> 1); for (let i = 0; i < c; i++) s[n - 1 - i] *= Math.sin(Math.PI / 2 * i / c) ** 2; for (let i = 0; i < 20; i++) s[i] *= i / 20;
  const k = dB(L - gurluk(s)), D = dB(T - 5), Tt = dB(T); return s.map(x => { x *= k; const a = Math.abs(x); return a <= D ? x : Math.sign(x) * (D + (Tt - D) * Math.tanh((a - D) / (Tt - D))); });   // yalnız tepeye değer
}
function yaz(yol, s) { const b = Buffer.alloc(44 + s.length * 2); b.write("RIFF", 0); b.writeUInt32LE(36 + s.length * 2, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(R, 24); b.writeUInt32LE(R * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write("data", 36); b.writeUInt32LE(s.length * 2, 40); s.forEach((x, i) => b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, x)) * 32767), 44 + i * 2)); fs.mkdirSync(path.dirname(yol), { recursive: true }); fs.writeFileSync(yol, b); }

if (path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const yok = []; let n = 0;
  for (const [ad, t] of Object.entries(TARIF)) if (ad.startsWith(SUZGEC)) t.al.forEach((c, i) => { const s = kes(c, t.m); if (!s) return yok.push(`${ad}_${i + 1}`); yaz(path.join(CIKIS, `${ad}_${i + 1}.wav`), bitir(s, t)); n++; });
  console.log(`${n} dosya -> ${CIKIS}` + (yok.length ? `\nkaydı yok: ${yok.join(", ")}` : ""));
}
