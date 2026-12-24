// Beş ağır an: balta yere iner, domuz duvara çarpar, oyuncu can kaybeder, düşman küle döner, Körmös gökten gelir. Kredi harcamaz, eldeki kayıtlardan kurulur.
// Çalıştırma: node agir.mjs <çıkış klasörü> [ad süzgeci]
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { oku, gurluk } from "./nesne.mjs";
const KOK = path.dirname(fileURLToPath(import.meta.url)), R = 44100, ms = x => Math.round(R * x / 1000), dB = x => 10 ** (x / 20);

// ---------- tarif. L: gürlük hedefi, T: tepe tavanı, m: en uzun (ms), son: söndürme (ms), oy: 350-1000 Hz arası kaç dB oyulur (yay, ıslık, toynak ve baltanın kalkışı orada duracak)
// Katman: [kayıt, başlangıç ms, uzunluk ms, { d: tepe dB, g: gecikme ms, alt/ust: süzgeç Hz, sonus: sönme ms, gir: giriş ms, cik: çıkış ms, ters: tersten, yuksel: girişten sona kaç dB yükselir, hiz }]
export const TARIF = {
  // Demir ağız taşı yarar (4_agir_inis_B oyunda hiç kullanılmadı), altında yerin tok darbesi; 150 ms'de kırıklar
  balta_yer: { L: -13.5, T: -3.5, m: 620, son: 200, oy: -12, al: [
    [["4_agir_inis_B", 269, 118, { d: 0, ust: 4000 }], ["yer_kaynak_1", 316, 80, { d: -5 }], ["tas_kaynak_1", 105, 100, { d: -7, g: 8 }], ["yer_kaynak_1", 350, 160, { d: -17, g: 40, gir: 30, cik: 90, ust: 2500 }], ["dik_tas_2", 815, 200, { d: -13, g: 150 }], ["perde_1", 1435, 420, { d: -14, g: 165, alt: 350 }]],
    [["4_agir_inis_B", 306, 70, { d: 0, ust: 4000 }], ["iri_tas_2", 33, 110, { d: -4 }], ["tas_kaynak_2", 830, 50, { d: -9 }], ["yer_kaynak_1", 355, 160, { d: -17, g: 45, gir: 30, cik: 90, ust: 2500 }], ["dik_tas_2", 690, 150, { d: -14, g: 155, ust: 2500 }], ["perde_1", 1575, 420, { d: -13, g: 170, alt: 350 }]]] },
  // Kalın gövde kayaya: parlak tık yok (cakis'e benzetiyordu), gövde 120 ms taşa sürtünür, sonunda taş dökülür
  domuz_duvar: { L: -14.5, T: -4, m: 440, son: 110, oy: -4, al: [
    [["dik_tas_2", 673, 170, { d: 0, alt: 70, ust: 900 }], ["iri_tas_2", 45, 230, { d: -3, g: 12, gir: 12, alt: 110, ust: 1400 }], ["govde_kaynak_3_darbe", 172, 90, { d: -10, ust: 1200 }], ["perde_1", 1660, 260, { d: -11, g: 150, alt: 400 }]],
    [["dik_tas_2", 743, 150, { d: 0, alt: 80, ust: 900 }], ["iri_tas_2", 160, 240, { d: -3, g: 8, gir: 12, alt: 110, ust: 1400 }], ["dik_tas_3", 635, 60, { d: -4, g: 55, ust: 900 }], ["perde_1", 1740, 260, { d: -10, g: 150, alt: 400 }]]] },
  // Boğuk ve yakın: kumaşın altındaki gövde; 95 ms'de önlük geri vurur
  can_gitti: { L: -14, T: -4, m: 245, son: 70, al: [
    [["2_isabet_B", 36, 130, { d: 0, alt: 200, ust: 900 }], ["bez_1", 678, 90, { d: -3 }], ["bez_1", 798, 140, { d: -6, g: 95 }]],
    [["2_isabet_B", 46, 130, { d: 0, alt: 180, ust: 800, hiz: 1.1 }], ["dik_tas_3", 685, 60, { d: -4, alt: 180, ust: 900 }], ["bez_1", 690, 95, { d: -7 }], ["bez_1", 570, 135, { d: -13, g: 95 }]],
    [["2_isabet_B", 58, 130, { d: 0, alt: 200, ust: 850, hiz: 0.88 }], ["bez_1", 672, 100, { d: -4, hiz: 0.9 }], ["bez_1", 815, 150, { d: -6, g: 90 }]]] },
  // Kuru dökülme: ince taneler (perde_1'in son çakılları) ve altında kül. 2000 Hz altı kesik, uyarıların yerine girmez
  dusman_kul: { L: -25, T: -9, m: 520, son: 220, al: [
    [["perde_1", 1740, 500, { d: 0, alt: 2000, sonus: 260, gir: 15 }], ["govde_kaynak_2_dokulme", 640, 520, { d: -7, alt: 2000, sonus: 230, gir: 25 }]],
    [["perde_1", 1990, 500, { d: 0, alt: 2000, sonus: 300, gir: 15 }], ["govde_kaynak_2_dokulme", 860, 420, { d: -7, g: 40, alt: 2000, sonus: 190, gir: 60 }]],
    [["perde_1", 1555, 480, { d: 0, alt: 2000, sonus: 260, gir: 15 }], ["2_isabet_B", 100, 400, { d: -7, alt: 2000, gir: 25 }]]] },
  // Uzak taş çatlağı, sonra yaklaşan kuru akış; 500 ms'de kesilir. Perdesi yok: ıslık bombaya benzerdi
  gok_in: { L: -17, T: -5, m: 500, son: 15, oy: -9, al: [
    [["tas_kaynak_1", 48, 150, { d: -8, alt: 150, ust: 1400 }], ["govde_kaynak_2_dokulme", 555, 390, { d: 0, g: 105, ust: 2600, ters: 1, yuksel: 24, cik: 15 }]],
    [["tas_kaynak_1", 163, 150, { d: -2, alt: 150, ust: 1400 }], ["govde_kaynak_2_dokulme", 850, 390, { d: 0, g: 105, ust: 2600, ters: 1, yuksel: 24, cik: 15 }]]] },
};

// ---------- araçlar
const HAM = {}, yeri = ad => ["kirilma_uret/ham_wav/nesne", "kirilma_uret/ham_wav", "takim_uret/ham_wav", "setler/set_4", "darbe_uret/ham_wav"].map(k => path.join(KOK, "..", k, ad + ".wav")).find(f => fs.existsSync(f));
const tepe = s => s.reduce((m, x) => Math.max(m, Math.abs(x)), 0), yumusak = x => Math.sin(Math.PI / 2 * Math.min(1, Math.max(0, x))) ** 2;
function suz(s, f, tiz) {   // 2. derece Butterworth, iki kez
  const K = Math.tan(Math.PI * f / R), a = 1 + K * Math.SQRT2 + K * K, b = tiz ? [1 / a, -2 / a, 1 / a] : [K * K / a, 2 * K * K / a, K * K / a], a1 = 2 * (K * K - 1) / a, a2 = (1 - K * Math.SQRT2 + K * K) / a;
  for (let k = 0; k < 2; k++) { let x1 = 0, x2 = 0, y1 = 0, y2 = 0; s = s.map(x => { const y = b[0] * x + b[1] * x1 + b[2] * x2 - a1 * y1 - a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y; return y; }); } return s;
}
function oyuk(s, f, Q, d) { const A = 10 ** (d / 40), w = 2 * Math.PI * f / R, al = Math.sin(w) / 2 / Q, c = Math.cos(w), a = 1 + al / A, b0 = (1 + al * A) / a, b1 = -2 * c / a, b2 = (1 - al * A) / a, a2 = (1 - al / A) / a; let x1 = 0, x2 = 0, y1 = 0, y2 = 0; return s.map(x => { const y = b0 * x + b1 * x1 + b2 * x2 - b1 * y1 - a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y; return y; }); }
function katman([ad, t, m, { alt, ust, sonus, gir = 0.5, cik = Math.min(60, m / 2), ters, yuksel, hiz = 1 }]) {
  const f = yeri(ad); if (!f) throw new Error("kayıt yok: " + ad); const h = HAM[ad] ??= oku(f), b = ms(t), n = Math.min(ms(m), Math.floor((h.length - b - 2) / hiz)); let s = new Float64Array(n);
  for (let i = 0; i < n; i++) { const x = b + i * hiz, j = Math.floor(x); s[i] = h[j] + (h[j + 1] - h[j]) * (x - j); }
  if (ters) s.reverse(); if (alt) s = suz(s, alt, true); if (ust) s = suz(s, ust, false);
  return s.map((x, i) => { const z = i / R * 1000, son = n / R * 1000 - z; return x * yumusak(z / gir) * yumusak(son / cik) * (sonus ? Math.exp(-z / sonus) : 1) * (yuksel ? dB(yuksel * (i / n - 1)) : 1); });
}
export function kur(c, { L, T, m, son, oy }) {
  let o = new Float64Array(ms(m)); for (const k of c) { const s = katman(k), g = dB(k[3].d) / tepe(s), b = ms(k[3].g ?? 0); s.forEach((x, i) => { if (i + b < o.length) o[i + b] += x * g; }); }
  o = suz(o, 35, true); if (oy) o = oyuk(o, 620, 0.75, oy); const e = tepe(o); let n = o.length; while (n > ms(40) && Math.abs(o[n - 1]) < e * 0.004) n--; o = o.slice(0, n); const w = Math.min(ms(son), n >> 1); for (let i = 0; i < w; i++) o[n - 1 - i] *= yumusak(i / w);
  const D = dB(T - 5), Tt = dB(T); let k = 1, y = o; for (let i = 0; i < 8; i++) { k *= dB(L - gurluk(y)); y = o.map(x => { x *= k; const a = Math.abs(x); return a <= D ? x : Math.sign(x) * (D + (Tt - D) * Math.tanh((a - D) / (Tt - D))); }); } return y;
}
export function yaz(yol, s) { const b = Buffer.alloc(44 + s.length * 2); b.write("RIFF", 0); b.writeUInt32LE(36 + s.length * 2, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(R, 24); b.writeUInt32LE(R * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write("data", 36); b.writeUInt32LE(s.length * 2, 40); s.forEach((x, i) => b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, x)) * 32767), 44 + i * 2)); fs.writeFileSync(yol, b); }

if (path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const [, , cikis, suzgec = ""] = process.argv; if (!cikis) throw new Error("çıkış klasörü ver"); fs.mkdirSync(cikis, { recursive: true });
  for (const [ad, t] of Object.entries(TARIF)) if (ad.startsWith(suzgec)) t.al.forEach((c, i) => yaz(path.join(cikis, `${ad}_${i + 1}.wav`), kur(c, t)));
}
