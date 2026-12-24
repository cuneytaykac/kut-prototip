// Katmanlı kılıç sesi takımları. Kredi harcamaz: ilk turun ham sesleri + kodla üretilen katmanlar.
// Çalıştırma: node uret.mjs            -> ../setler/set_1 ... set_5
// ham_wav/ içindekiler ../ham/*.mp3 dosyalarının 44,1 kHz 16 bit karşılıklarıdır.
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url";
const KOK = path.dirname(fileURLToPath(import.meta.url)), R = 44100, TAU = 2 * Math.PI;
const ms = x => Math.round(R * x / 1000), dB = x => 10 ** (x / 20), kis = (x, a, b) => Math.min(b, Math.max(a, x));

// ---------- temel araçlar
const zar = t => () => { t |= 0; t = t + 0x6D2B79F5 | 0; let x = Math.imul(t ^ t >>> 15, 1 | t); x = x + Math.imul(x ^ x >>> 7, 61 | x) ^ x; return ((x ^ x >>> 14) >>> 0) / 4294967296; };
const bos = m => new Float64Array(ms(m));
const gurultu = (m, z) => bos(m).map(() => z() * 2 - 1);
const zarfla = (s, f) => s.map((x, i) => x * f(i / R * 1000));                       // f(ms)
const vurma = (gir, sonus) => t => (t < gir ? 0.5 - 0.5 * Math.cos(Math.PI * t / gir) : 1) * Math.exp(-Math.max(0, t - gir) / sonus);
const yay = (tepe, once, sonra, us = 1.4) => t => Math.exp(-((Math.abs(t - tepe) / (t < tepe ? once : sonra)) ** (t < tepe ? 2 : us)));
const cizgi = (...n) => t => { let i = 0; while (i < n.length - 2 && t > n[i + 1][0]) i++; const [a, x] = n[i], [b, y] = n[i + 1], k = kis((t - a) / (b - a), 0, 1); return x * (y / x) ** k; };  // üstel geçiş
function suz(s, tur, f, Q = 0.8) {                                                     // zamanla kayabilen süzgeç
  let a = 0, b = 0; const o = new Float64Array(s.length), oynar = typeof f === "function"; let g = Math.tan(Math.PI * (oynar ? f(0) : f) / R); const k = 1 / Q;
  for (let i = 0; i < s.length; i++) {
    if (oynar && i % 16 === 0) g = Math.tan(Math.PI * kis(f(i / R * 1000), 20, 18000) / R);
    const v1 = (a + g * (s[i] - b)) / (1 + g * (g + k)), v2 = b + g * v1; a = 2 * v1 - a; b = 2 * v2 - b;
    o[i] = tur === "bant" ? v1 * k : tur === "pes" ? v2 : s[i] - k * v1 - v2;
  }
  return o;
}
const tepeRms = (s, n = ms(5)) => { let m = 0; for (let i = 0; i + n <= s.length; i += n) { let t = 0; for (let j = i; j < i + n; j++) t += s[j] * s[j]; m = Math.max(m, t / n); } return Math.sqrt(m) || 1; };
let oyna = null;                                                                         // çeşidin zarı: her katmanın düzeyini ±2,5 dB oynatır
const duzey = (s, d) => { const k = dB(d + (oyna ? (oyna() - 0.5) * 5 : 0)) / tepeRms(s); return s.map(x => x * k); };    // en gür 5 ms'yi d dB yapar
const karistir = (m, ...k) => { const o = bos(m); for (const [s, bas = 0] of k) { const b = ms(bas); for (let i = 0; i < s.length && i + b < o.length; i++) o[i + b] += s[i]; } return o; };

// Demir: kısa bir gürültü çarpması uyumsuz tınlayıcıları uyarır (davuldaki gibi kayan pes ses yok)
function demir(m, perde, kipler, z, carpma = 1.2) {
  const u = zarfla(gurultu(m, z), t => Math.exp(-t / carpma)), o = bos(m);
  for (const [f0, a, sonus] of kipler) for (const [kay, ek] of [[1, 1], [1.004 + z() * 0.007, 0.35]]) {
    const f = perde * f0 * kay * (1 + (z() - 0.5) * 0.012), r = Math.exp(-1 / (sonus / 1000 * R)), c = 2 * r * Math.cos(TAU * f / R), g = a * ek * (oyna ? 0.55 + 0.9 * oyna() : 1) * Math.sin(TAU * f / R); let y1 = 0, y2 = 0;
    for (let i = 0; i < o.length; i++) { const y = u[i] * g + c * y1 - r * r * y2; y2 = y1; y1 = y; o[i] += y * Math.min(1, i / 12); }
  }
  return o;
}
// Kül, kor, moloz: seyrek küçük taneler; yogun(ms) = saniyedeki tane
function tane(m, yogun, [f1, f2], z, [k1, k2] = [0.3, 1.6], guc = () => 1) {
  const o = bos(m);
  for (let i = 0; i < o.length; i++) if (z() < yogun(i / R * 1000) / R) {
    const f = f1 * (f2 / f1) ** z(), s = k1 + (k2 - k1) * z(), a = (0.25 + 0.75 * z() ** 2) * guc(i / R * 1000), n = ms(s * 6), faz = z() * TAU;
    for (let j = 0; j < n && i + j < o.length; j++) o[i + j] += a * Math.exp(-j / R * 1000 / s) * (0.6 * Math.sin(TAU * f * j / R + faz) + 0.4 * (z() * 2 - 1));
  }
  return o;
}
function oku(ad) {
  const b = fs.readFileSync(path.join(KOK, "ham_wav", ad + ".wav")); let p = 12, kan = 2, veri;
  while (p < b.length) { const k = b.toString("latin1", p, p + 4), n = b.readUInt32LE(p + 4); if (k === "fmt ") kan = b.readUInt16LE(p + 10); if (k === "data") { veri = b.subarray(p + 8, Math.min(b.length, p + 8 + n)); break; } p += 8 + n + (n & 1); }
  const o = new Float64Array(Math.floor(veri.length / 2 / kan)); for (let i = 0; i < o.length; i++) { let t = 0; for (let c = 0; c < kan; c++) t += veri.readInt16LE((i * kan + c) * 2); o[i] = t / kan / 32768; } return o;
}
const HAM = {};
// Ham sesten parça: bas = "tepe" (en gür andan başlar) ya da ms; hiz = perde
function ham(ad, m, { bas = "tepe", hiz = 1, ust = 0, alt = 0, gir = 1, cik = 0.4, kay = 0 } = {}) {
  const s = HAM[ad] ??= oku(ad); let b;
  if (bas === "tepe") { const n = ms(5); let e = 0, y = 0; for (let i = 0; i + n < s.length; i += n) { let t = 0; for (let j = i; j < i + n; j++) t += s[j] * s[j]; if (t > e) { e = t; y = i; } } b = Math.max(0, y - ms(1)); } else b = ms(bas);
  b += ms(kay); let o = bos(m); for (let i = 0; i < o.length; i++) { const x = b + i * hiz, j = Math.floor(x); if (j + 1 >= s.length) break; o[i] = s[j] + (s[j + 1] - s[j]) * (x - j); }
  if (alt) o = suz(o, "tiz", alt, 0.7); if (ust) o = suz(o, "pes", ust, 0.7);
  const son = m * (1 - cik); return zarfla(o, t => Math.min(1, t / gir) * (t > son ? Math.cos(Math.PI / 2 * (t - son) / (m - son)) ** 2 : 1));
}
const pes = (m, f, sonus, z, Q = 0.8) => zarfla(suz(suz(gurultu(m + 30, z), "bant", f, Q), "tiz", 45, 0.7).slice(ms(30)), vurma(0.8, sonus));   // tınısız ağırlık
const tik = (m, f, sonus, z) => zarfla(suz(gurultu(m, z), "tiz", f, 0.7), vurma(0.15, sonus));                                                 // temas anı
const govde = (m, f, sonus, z, Q = 0.9) => zarfla(suz(gurultu(m + 10, z), "bant", f, Q).slice(ms(10)), vurma(0.5, sonus));

// ---------- son işlem: doyurma, gürlük, tavan
function kAgirlik(s) {
  const bq = (s, b0, b1, b2, a1, a2) => { let x1 = 0, x2 = 0, y1 = 0, y2 = 0; return s.map(x => { const y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y; return y; }); };
  let K = Math.tan(Math.PI * 1681.974450955533 / R), Q = 0.7071752369554196, Vh = dB(3.999843853973347), Vb = Vh ** 0.4996667741545416, a0 = 1 + K / Q + K * K;
  s = bq(s, (Vh + Vb * K / Q + K * K) / a0, 2 * (K * K - Vh) / a0, (Vh - Vb * K / Q + K * K) / a0, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0);
  K = Math.tan(Math.PI * 38.13547087602444 / R); Q = 0.5003270373238773; a0 = 1 + K / Q + K * K; return bq(s, 1, -2, 1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0);
}
function gurluk(s) { const k = kAgirlik(karistir(s.length / R * 1000 + 100, [s])), n = ms(100), h = n >> 2; let e = 0; for (let i = 0; i + n <= k.length; i += h) { let t = 0; for (let j = i; j < i + n; j++) t += k[j] * k[j]; e = Math.max(e, t / n); } return 10 * Math.log10(e || 1e-12); }
const TAVAN = dB(-1.3), DIZ = dB(-7);
const yumusat = x => { const a = Math.abs(x); return a <= DIZ ? x : Math.sign(x) * (DIZ + (TAVAN - DIZ) * Math.tanh((a - DIZ) / (TAVAN - DIZ))); };
function bitir(s, hedef, { it = 1.5, son = 12, gir = 0 } = {}) {
  oyna = null; s = duzey(s, -6).map(x => Math.tanh(x * it) / it); s = suz(s, "tiz", 42, 0.7);
  let n = s.length, e = 0; for (const x of s) e = Math.max(e, Math.abs(x)); while (n > ms(60) && Math.abs(s[n - 1]) < e * 0.004) n--; s = s.slice(0, n);
  const c = ms(son); for (let i = 0; i < c; i++) s[n - 1 - i] *= 0.5 - 0.5 * Math.cos(Math.PI * i / c); const b = gir ? ms(gir) : 8; for (let i = 0; i < b; i++) s[i] *= gir ? 0.5 - 0.5 * Math.cos(Math.PI * i / b) : i / b;
  let k = 1, o = s; for (let i = 0; i < 12; i++) { k *= dB(hedef - gurluk(o)); o = s.map(x => yumusat(x * k)); } return o;
}
function yaz(yol, s) { const b = Buffer.alloc(44 + s.length * 2); b.write("RIFF", 0); b.writeUInt32LE(36 + s.length * 2, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(R, 24); b.writeUInt32LE(R * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write("data", 36); b.writeUInt32LE(s.length * 2, 40); s.forEach((x, i) => b.writeInt16LE(Math.round(kis(x, -1, 1) * 32767), 44 + i * 2)); fs.mkdirSync(path.dirname(yol), { recursive: true }); fs.writeFileSync(yol + ".gecici", b); fs.renameSync(yol + ".gecici", yol); }
const enGur = s => { const n = ms(5); let e = 0, y = 0; for (let i = 0; i + n <= s.length; i += n) { let t = 0; for (let j = i; j < i + n; j++) t += s[j] * s[j]; if (t > e) { e = t; y = i; } } return y / R * 1000 + 2.5; };

// ---------- takımlar. p = çeşidin perdesi, z = zar
const D = { savurma: -24, isabet: -16, hazirlik: -21, inis: -14, cakis: -14.5 };       // gürlük hedefleri (dB)
const ORS = [[1, 0.55, 40], [1.41, 0.75, 46], [1.93, 1, 44], [2.47, 0.9, 38], [3.1, 0.8, 33], [3.83, 0.65, 27], [4.62, 0.5, 22], [5.6, 0.4, 17], [6.9, 0.25, 13]];   // örs: açık, kısa çınlama
const PASLI = [[1, 1.1, 18], [1.69, 1.3, 30], [2.39, 1.1, 30], [3.65, 0.75, 24], [5.45, 0.45, 17], [8, 0.2, 11]];   // sönük, boğuk demir
const uzat = (k, x) => k.map(([f, a, s]) => [f, a, s * x]);
// Savurma: havayı yaran kılıcın sesi hızla birlikte tizleşir (f ~ hız) ve güçlenir (~ hız^us). Kılıcın boyundaki beş nokta ayrı hızda gider; toplamları ıslık değil esinti olur.
const hiz = (tepe, once, sonra) => t => t < tepe ? Math.exp(-(((tepe - t) / once) ** 2)) : Math.exp(-(((t - tepe) / sonra) ** 1.5));
function esinti(m, v, f, z, { us = 2.4, Q = 1.1, ust = 5200, alt = 180 } = {}) {
  const o = bos(m), g = Array.from({ length: 24 }, () => z() * 2 - 1), dalga = t => { const i = t / 17, j = Math.floor(i), k = 0.5 - 0.5 * Math.cos(Math.PI * (i - j)); return 1 + 0.12 * (g[j] + (g[j + 1] - g[j]) * k); };   // havanın hafif dalgalanması
  for (const r of [0.4, 0.55, 0.7, 0.85, 1]) { const s = suz(gurultu(m + 40, z), "bant", t => f * r * (0.35 + 0.65 * v(Math.max(0, t - 40))), Q).slice(ms(40)); for (let i = 0; i < o.length; i++) { const t = i / R * 1000; o[i] += s[i] * r * (0.3 + 0.7 * r) * v(t) ** us * dalga(t); } }
  return suz(suz(suz(o, "pes", ust, 0.6), "pes", ust * 1.3, 0.6), "tiz", alt, 0.7);
}
// Çeşitler kombonun akışı gibi: 1 açılır, 2 daha çabuk ve ince döner, 3 daha dolgun ve uzun. Oyun karışık da çalabilir: hepsinin tepesi 50 ms dolayında.
const AKIS = c => [{ p: 1, once: 27, sonra: 78 }, { p: 1.12, once: 25, sonra: 64 }, { p: 0.86, once: 30, sonra: 92 }][c];
const TAKIM = {
  set_1: {  // ÖRS: temiz tek vuruş, açık kısa çınlama
    savurma: (_, z, c) => { const { p, once, sonra } = AKIS(c), v = hiz(50, once, sonra);       // yalnız hava
      return karistir(235, [duzey(esinti(235, v, 2300 * p, z), -6)], [duzey(esinti(235, hiz(46, once * 1.15, sonra * 1.1), 950 * p, z, { us: 2 }), -13)]); },
    isabet: (p, z) => { const q = p ** 0.35; return karistir(270,       // çınlamanın perdesi az oynar: perde değişince ezgi gibi duyulur
      [duzey(tik(40, 3000, 2, z), -6)],
      [duzey(pes(120, 185 * p, 17, z), -9)],
      [duzey(govde(100, 1050 * p, 11, z), -8)],
      [duzey(ham("4_agir_inis_A", 170, { hiz: p ** 0.5, alt: 500, ust: 9000, cik: 0.85 }), -11)],
      [duzey(demir(270, 1150 * q, ORS, z), -8), 0.3]); },
    hazirlik: (p, z) => karistir(410,
      [duzey(ham("3_agir_hazirlik_A", 376, { bas: 149, ust: 5000, gir: 60, cik: 0.04 }), -8), 30],
      [duzey(zarfla(suz(gurultu(410, z), "bant", cizgi([0, 350], [400, 2300]), 1.6), t => 0.03 + (t / 400) ** 2.4), -10)],
      [duzey(zarfla(demir(410, 1180, [[1, 1, 60], [1.53, 0.7, 50], [2.11, 0.4, 40]], z, 900), t => (t / 400) ** 3), -13)]),
    inis: (p, z) => karistir(560,
      [duzey(tik(50, 2200, 3, z), -9)],
      [duzey(pes(260, 120 * p, 38, z), -6)],
      [duzey(govde(200, 480 * p, 26, z), -7)],
      [duzey(ham("4_agir_inis_A", 175, { hiz: 0.85 * p, ust: 7000, cik: 0.7 }), -9)],
      [duzey(demir(560, 700 * p ** 0.35, uzat(ORS, 2.6), z, 1.8), -8), 0.3],
      [duzey(tane(420, t => 380 * Math.exp(-t / 120), [1500, 4500], z, [0.4, 2], t => Math.exp(-t / 130)), -20), 25]),
    cakis: (p, z) => karistir(480,
      [duzey(tik(50, 1800, 3.5, z), -11)],
      [duzey(pes(280, 88 * p, 55, z), -4)],
      [duzey(govde(200, 360 * p, 30, z), -7)],
      [duzey(ham("5_yere_cakis_B", 150, { hiz: 0.92 * p, ust: 6000, cik: 0.7 }), -9)],
      [duzey(demir(480, 560 * p ** 0.35, uzat(ORS, 1.9), z, 1.8), -10), 0.3],
      [duzey(tane(430, t => 700 * Math.exp(-t / 140), [1200, 4200], z, [0.4, 2.2], t => Math.exp(-t / 150)), -18), 20]),
  },
  set_2: {  // KÜL VE KOR: çınlama yok; önce saplanma, 16 ms sonra yarılan kömür, ardından dökülen kül
    savurma: (_, z, c) => { const { p, once, sonra } = AKIS(c), v = hiz(50, once, sonra);       // hava + yavaş giren pes gövde (gümlemesin diye vuruşu yok)
      return karistir(245, [duzey(esinti(245, v, 1500 * p, z, { ust: 4200 }), -8)],
        [duzey(zarfla(suz(suz(gurultu(245, z), "bant", t => 215 * p * (0.6 + 0.4 * v(t)), 0.9), "tiz", 95, 0.7), t => hiz(54, once * 1.35, sonra * 1.05)(t) ** 1.7), -7)]); },
    isabet: (p, z) => karistir(285,
      [duzey(zarfla(suz(gurultu(40, z), "bant", 1500 * p, 0.6), vurma(0.4, 4)), -9)],
      [duzey(pes(150, 150 * p, 24, z), -8)],
      [duzey(govde(130, 330 * p, 20, z, 0.75), -4)],
      [duzey(ham("2_isabet_B", 170, { hiz: 0.92 * p, alt: 250, ust: 3800, cik: 0.8 }), -11)],
      [duzey(zarfla(tane(110, () => 2600, [900, 3200], z, [0.6, 2.8]), t => Math.exp(-t / 24)), -8), 15],
      [duzey(tane(245, t => 900 * Math.exp(-t / 75), [2200, 5200], z, [0.2, 0.9], t => Math.exp(-t / 80)), -17), 32]),
    hazirlik: (p, z) => { const q = zar(7), y = Array.from({ length: 40 }, (_, i) => i > 11 ? 1 : 0.55 + 0.45 * q()), kor = t => { const i = t / 28, j = Math.floor(i); return y[j] + (y[j + 1] - y[j]) * (0.5 - 0.5 * Math.cos(Math.PI * (i - j))); };
      return karistir(410,
        [duzey(zarfla(suz(gurultu(410, z), "bant", cizgi([0, 240], [400, 1300]), 0.8), t => 0.03 + (t / 400) ** 2.2 * kor(t)), -6)],
        [duzey(ham("3_agir_hazirlik_C", 400, { bas: 127, alt: 200, ust: 5000, gir: 70, cik: 0.04 }), -11), 8],
        [duzey(tane(405, t => 40 + 900 * (t / 400) ** 2.5, [1300, 4800], z, [0.3, 1.5], t => 0.3 + 0.7 * (t / 400) ** 2), -14)]); },
    inis: (p, z) => karistir(620,
      [duzey(zarfla(suz(gurultu(50, z), "bant", 1700 * p, 0.6), vurma(0.4, 5)), -9)],
      [duzey(pes(300, 92 * p, 60, z), -4)],
      [duzey(govde(220, 300 * p, 34, z, 0.7), -5)],
      [duzey(ham("4_agir_inis_B", 95, { hiz: 0.8 * p, ust: 5000, cik: 0.7 }), -9)],
      [duzey(tane(320, t => 2400 * Math.exp(-t / 70), [500, 2200], z, [0.6, 3.2], t => Math.exp(-t / 75)), -7), 14],
      [duzey(ham("5_yere_cakis_A", 420, { hiz: 0.8, alt: 700, ust: 4500, cik: 0.95, kay: 60 }), -19), 20],
      [duzey(tane(560, t => 420 * Math.exp(-t / 170), [2000, 5200], z, [0.2, 1.2], t => Math.exp(-t / 190)), -20), 40]),
    cakis: (p, z) => karistir(560,
      [duzey(zarfla(suz(gurultu(50, z), "bant", 1300 * p, 0.6), vurma(0.4, 6)), -10)],
      [duzey(pes(300, 80 * p, 62, z), -4)],
      [duzey(govde(220, 245 * p, 38, z, 0.7), -5)],
      [duzey(ham("5_yere_cakis_A", 380, { hiz: 0.78 * p, ust: 4200, cik: 0.9 }), -12)],
      [duzey(tane(520, t => 1600 * Math.exp(-t / 120), [800, 3600], z, [0.3, 2], t => Math.exp(-t / 130)), -9), 14]),
  },
  set_3: {  // ESKİ DEMİR: boğuk kalın demir; gevşek parça 34 ms sonra bir daha vurur, sonra sürter
    savurma: (_, z, c) => { const { p, once, sonra } = AKIS(c), v = hiz(50, once, sonra), zari = oyna; oyna = null;       // hava + sonda kısık, kısa demir; kipler 3 kHz altında, üç çeşitte aynı düzeyde
      const tini = duzey(suz(zarfla(demir(150, 1, [[1130, 0.7, 24], [1490, 1, 22], [1870, 0.8, 19], [2410, 0.5, 15]], z, 9), t => 1 - Math.exp(-t / 7)), "pes", 3200, 0.7), -22); oyna = zari;
      return karistir(240, [duzey(esinti(240, v, 1950 * p, z, { ust: 4600 }), -6)], [duzey(esinti(240, hiz(47, once * 1.1, sonra), 700 * p, z, { us: 2 }), -12)],
        [tini, 84 + 6 * c]); },
    isabet: (p, z) => karistir(280,
      [duzey(tik(30, 1100, 2.2, z), -13)],
      [duzey(pes(140, 112 * p, 24, z), -7)],
      [duzey(demir(220, 300 * p, PASLI, z, 2.2), -4)],
      [duzey(ham("2_isabet_C", 150, { hiz: 0.8 * p, alt: 300, ust: 4500, cik: 0.85 }), -11)],
      [duzey(demir(160, 460 * p, PASLI, z, 1.6), -13), 31 + 7 * z()],
      [duzey(zarfla(suz(tane(210, () => 1500, [650, 1700], z, [0.6, 2.4]), "bant", cizgi([0, 1600 * p], [210, 850 * p]), 1.4), t => Math.exp(-t / 55)), -11), 40]),
    hazirlik: (p, z) => { const o = bos(410); let f = 0.9; for (let i = 0; i < o.length; i++) { const t = i / R * 1000; f += (22 + 58 * (t / 400) ** 1.6) * (0.85 + 0.3 * z()) / R; if (f >= 1) { f -= 1; o[i] = 0.7 + 0.3 * z(); } }   // tutuk sürtünme: seyrekten sıka
      let g = bos(410); for (const [h, a] of [[290, 1], [455, 0.8], [760, 0.7], [1240, 0.5], [2100, 0.35]]) { const s = suz(o, "bant", cizgi([0, h * 0.86], [400, h * 1.12]), 9); s.forEach((x, i) => g[i] += a * x); }
      return karistir(410,
        [duzey(zarfla(g, t => 0.04 + (t / 400) ** 2), -6)],
        [duzey(ham("3_agir_hazirlik_B", 390, { bas: 150, hiz: 0.46, ust: 4200, gir: 90, cik: 0.04 }), -15), 18],
        [duzey(zarfla(suz(gurultu(410, z), "bant", cizgi([0, 300], [400, 1500]), 1), t => (t / 400) ** 2.4), -11)]); },
    inis: (p, z) => karistir(520,
      [duzey(tik(40, 1300, 3.2, z), -10)],
      [duzey(pes(280, 84 * p, 58, z), -4)],
      [duzey(demir(420, 285 * p, PASLI.map(([f, a, s]) => [f, a, f < 1.6 ? 18 : f < 2.5 ? 30 : s * 2.2]), z, 2.6), -3)],
      [duzey(demir(260, 470 * p, uzat(PASLI, 1.5), z, 2), -12), 44 + 10 * z()],
      [duzey(ham("4_agir_inis_C", 260, { hiz: 0.7 * p, ust: 4500, cik: 0.8 }), -10)],
      [duzey(ham("4_agir_inis_B", 90, { hiz: 0.7 * p, ust: 3800, cik: 0.7 }), -12)],
      [duzey(zarfla(suz(tane(360, t => 1200 * Math.exp(-t / 100), [600, 1900], z, [0.7, 3]), "bant", cizgi([0, 1700 * p], [360, 800 * p]), 1.1), t => Math.exp(-t / 100)), -14), 18]),
    cakis: (p, z) => karistir(460,
      [duzey(tik(40, 1200, 3.4, z), -11)],
      [duzey(pes(300, 78 * p, 52, z), -6)],
      [duzey(demir(300, 250 * p, PASLI.map(([f, a, s]) => [f, a, f < 1.8 ? 18 : f < 2.5 ? 28 : s * 1.8]), z, 2.8), -4)],
      [duzey(ham("5_yere_cakis_C", 260, { hiz: 0.75 * p, ust: 4200, cik: 0.85 }), -11)],
      [duzey(ham("5_yere_cakis_B", 120, { hiz: 0.75 * p, ust: 3500, cik: 0.7 }), -11)],
      [duzey(tane(400, t => 650 * Math.exp(-t / 120), [700, 2600], z, [0.5, 2.6], t => Math.exp(-t / 130)), -18), 25]),
  },
};
// set_5: seçimin (savurma set_2, gerisi set_1) ince ayarlısı. Aynı zarlar, aynı katmanlar; yalnız aşağıdakiler eklenir.
// Çınlama: set_1'de üç çeşit aynı çınlamanın kaydırılmış hâliydi (ezgi gibi). Burada perde aynı kalır, kiplerin arası çeşitten çeşide açılıp kapanır.
const AYIR = [[1, 1, 1, 1, 1, 1, 1, 1, 1], [0.972, 1.036, 0.978, 1.032, 0.966, 1.028, 1.03, 0.97, 1.012], [1.034, 0.968, 1.03, 0.972, 1.034, 0.968, 0.98, 1.034, 0.98]];
const ayir = (c, x = 1) => ORS.map(([f, a, s], i) => [f * AYIR[c][i], a, s * x]);
// Gövde kendi zarını atar: eski katmanların zarı kaymaz. Üstü kesik: çınlamayı ve molozu örtmez. Kayan pes ses yok, yalnız süzülmüş gürültü (davul olmasın)
let ekZar = 0;
const ekle = (no, m, ...k) => { const y = oyna, z = zar(9000 + no + 100 * ekZar); oyna = null; const s = karistir(m, ...k.map(([f, sonus, d, Q = 0.8, gir = 0.8]) => [duzey(zarfla(suz(suz(suz(suz(gurultu(m + 30, z), "bant", f, Q), "pes", f * 1.7, 0.7), "pes", f * 2.2, 0.6), "tiz", 55, 0.7).slice(ms(30)), vurma(gir, sonus)), d)])); oyna = y; return s; };
TAKIM.set_5 = {
    savurma: TAKIM.set_2.savurma,
    isabet: (p, z, c) => { const q = p ** 0.35; return karistir(270,
      [duzey(tik(40, 3000, 2, z), -6)],
      [duzey(pes(120, 185 * p, 17, z), -9)],
      [duzey(govde(100, 1050 * p, 11, z), -8)],
      [duzey(ham("4_agir_inis_A", 170, { hiz: [1, 0.988, 1.012][c], alt: 500, ust: 9000, cik: 0.85 }), -11)],
      [duzey(demir(270, 1150, ayir(c), z), -8), 0.3],
      [ekle(c, 190, [225, 34, [-9.5, -10.5, -8.5][c]], [560, 26, [-7.5, -13, -10.5][c]])]); },
    hazirlik: TAKIM.set_1.hazirlik,
    inis: (p, z, c) => karistir(560,
      [duzey(tik(50, 2200, 3, z), -9)],
      [duzey(pes(260, 120 * p, 38, z), -6)],
      [duzey(govde(200, 480 * p, 26, z), -7)],
      [duzey(ham("4_agir_inis_A", 175, { hiz: [0.85, 0.838][c], ust: 7000, cik: 0.7 }), -9)],
      [duzey(demir(560, 700, ayir(c, 2.6), z, 1.8), -8), 0.3],
      [duzey(tane(420, t => 380 * Math.exp(-t / 120), [1500, 4500], z, [0.4, 2], t => Math.exp(-t / 130)), -20), 25],
      [ekle(10 + c, 380, [100, 65, -12], [215, 62, -10.5], [560, 50, -9.5])]),
    cakis: (p, z, c) => karistir(480,
      [duzey(tik(50, 1800, 3.5, z), -11)],
      [duzey(pes(280, 88 * p, 55, z), -4)],
      [duzey(govde(200, 360 * p, 30, z), -7)],
      [duzey(ham("5_yere_cakis_B", 150, { hiz: 0.92 * p, ust: 6000, cik: 0.7 }), -9)],
      [duzey(demir(480, 560, ayir(c, 1.9), z, 1.8), -7.5), 0.3],
      [duzey(tane(430, t => 700 * Math.exp(-t / 140), [1200, 4200], z, [0.4, 2.2], t => Math.exp(-t / 150)), -18), 20],
      [ekle(20 + c, 470, [95, 85, -9], [240, 85, -8.5], [680, 70, [-5, -3.5][c]])]),
};
const INCE = { isabet: -16, inis: -13.5, cakis: -12 };                                // set_5: hafif < ağır < çakış
// Hazırlık oyunda 417 ms'de inişle kesilir (60 ms'de kısılır), perdesi de ±%5 oynar. 410 ms'lik dosya önce bitiyordu; son 70 ms'sinin düzlenmiş kopyası eklenir.
function uzatHazirlik(s, boy = 480) {
  const son = ms(394), par = ms(66), gec = ms(12), r = i => { const a = kis(i - ms(15), 0, son - ms(30)); let t = 0; for (let j = a; j < a + ms(30); j++) t += s[j] * s[j]; return Math.sqrt(t / ms(30)); }, o = bos(boy); o.set(s.slice(0, son));
  const tam = (r(son - ms(15)) + r(son - ms(45))) / 2, k = s.slice(son - par, son).map((x, i) => x * tam / r(son - par + i));
  for (let b = son - gec; b < o.length; b += par - gec) for (let i = 0; i < par && b + i < o.length; i++) { const a = Math.min(1, i / gec); o[b + i] = o[b + i] * Math.cos(Math.PI / 2 * a) * (i < gec ? 1 : 0) + k[i] * Math.sin(Math.PI / 2 * a); }
  const c = ms(14); for (let i = 0; i < c; i++) o[o.length - 1 - i] *= 0.5 - 0.5 * Math.cos(Math.PI * i / c); return o;
}

const ADET = { savurma: 3, isabet: 3, hazirlik: 1, inis: 2, cakis: 2 }, PERDE = [1, 0.92, 1.09], IT = { set_1: 1.3, set_2: 1.5, set_3: 2.2 };
const EN_UZUN = { savurma: 250, isabet: 300, hazirlik: 410, inis: 700, cakis: 600 };
const dosyalar = fs.readdirSync(path.join(KOK, "ham_wav")).length; if (!dosyalar) throw new Error("ham_wav bos");
const CIKIS = process.argv[2] ?? path.join(KOK, "..", "setler"), kaynak = (t, ad) => t !== "set_5" ? t : ad === "savurma" ? "set_2" : "set_1", TUTULAN = {};
for (const [t, i] of Object.entries(TAKIM)) for (const [ad, yap] of Object.entries(i)) for (let c = 0; c < ADET[ad]; c++) {
  const vurus = ["isabet", "inis", "cakis"].includes(ad), k = kaynak(t, ad), n = +k.at(-1); let s, dene = TUTULAN[k + ad + c] ?? 0; const ince = t === "set_5" && vurus; ekZar = 0;   // set_5 kaynağının zarını kullanır; tepe gecikirse yalnız eklenen gövde yeniden atılır
  do { oyna = zar(5000 * n + 31 * ad.length + 101 * c + dene); s = bitir(yap(PERDE[c], zar(1000 * n + 97 * ad.length + 13 * c + 7 * dene), c), t === "set_5" ? INCE[ad] ?? D[ad] : D[ad], { it: IT[k], son: ad === "hazirlik" ? 14 : ad === "savurma" ? 25 : 12, gir: ad === "savurma" ? 12 : 0 }); } while ((vurus ? enGur(s) > 7.5 : ad === "savurma" && Math.abs(enGur(s) - 50) > 6) && (ince ? ++ekZar : ++dene) < 40);   // gürültü rastgele; en gür anı yerine düşen zar tutulur
  TUTULAN[t + ad + c] = dene; if (s.length > ms(EN_UZUN[ad])) s = s.slice(0, ms(EN_UZUN[ad])); if (t === "set_5" && ad === "hazirlik") s = uzatHazirlik(s);
  const d = ADET[ad] === 1 ? ad : `${ad}_${c + 1}`; yaz(path.join(CIKIS, t, d + ".wav"), s); console.log(t, d.padEnd(10), Math.round(s.length / R * 1000) + " ms", "zar " + dene + (ekZar ? " ek " + ekZar : ""));
}
// set_4: kullanıcının seçimi, hiç dokunulmadan
fs.mkdirSync(path.join(CIKIS, "set_4"), { recursive: true });
for (const ad of fs.readdirSync(path.join(CIKIS, "set_1")).filter(x => x.endsWith(".wav"))) fs.copyFileSync(path.join(CIKIS, ad.startsWith("savurma") ? "set_2" : "set_1", ad), path.join(CIKIS, "set_4", ad));
