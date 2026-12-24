// Kırıp parçalama sesleri. Kredi harcamaz: ham_wav/ içindeki sekiz ElevenLabs kaynağı (../ham_kirilma/*.mp3) kesilip katmanlanır.
// Çalıştırma: node kirilma.mjs [klasör]   -> ../setler/kirilma_1
// Kural: tek sert darbe, kısa nefes, sonra parçalar yağar. Darbe = çatırtı (tiz) + kaynağın vuruşu + tınısız alt gövde.
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url";
const KOK = path.dirname(fileURLToPath(import.meta.url)), SURUM = process.argv[3] ?? "1", CIKIS = process.argv[2] || path.join(KOK, "..", "setler", "kirilma_" + SURUM), R = 44100, TAU = 2 * Math.PI;
const ms = x => Math.round(R * x / 1000), dB = x => 10 ** (x / 20), kis = (x, a, b) => Math.min(b, Math.max(a, x)), bos = m => new Float64Array(ms(m));

// ---------- araçlar
const zar = t => () => { t |= 0; t = t + 0x6D2B79F5 | 0; let x = Math.imul(t ^ t >>> 15, 1 | t); x = x + Math.imul(x ^ x >>> 7, 61 | x) ^ x; return ((x ^ x >>> 14) >>> 0) / 4294967296; };
const gurultu = (m, z) => bos(m).map(() => z() * 2 - 1), zarfla = (s, f) => s.map((x, i) => x * f(i / R * 1000));
function suz(s, tur, f, Q = 0.7) {
  let a = 0, b = 0; const o = new Float64Array(s.length), oynar = typeof f === "function", k = 1 / Q; let g = Math.tan(Math.PI * (oynar ? f(0) : f) / R);
  for (let i = 0; i < s.length; i++) { if (oynar && i % 16 === 0) g = Math.tan(Math.PI * kis(f(i / R * 1000), 20, 18000) / R); const v1 = (a + g * (s[i] - b)) / (1 + g * (g + k)), v2 = b + g * v1; a = 2 * v1 - a; b = 2 * v2 - b; o[i] = tur === "bant" ? v1 * k : tur === "pes" ? v2 : s[i] - k * v1 - v2; }
  return o;
}
const enGur = (s, n = ms(5)) => { let m = 0, y = 0; for (let i = 0; i + n <= s.length; i += n >> 1) { let t = 0; for (let j = i; j < i + n; j++) t += s[j] * s[j]; if (t > m) { m = t; y = i; } } return [Math.sqrt(m / n) || 1, y]; };
const duzey = (s, d) => { const k = dB(d) / enGur(s)[0]; return s.map(x => x * k); };                                  // en gür 5 ms'yi d dB yapar
const karistir = (m, ...k) => { const o = bos(m); for (const [s, bas = 0] of k) { const b = ms(bas); for (let i = 0; i < s.length && i + b < o.length; i++) o[i + b] += s[i]; } return o; };
const HAM = {};
function oku(ad) { const b = fs.readFileSync(path.join(KOK, "ham_wav", ad + ".wav")); let p = 12, kan = 2, v; while (p < b.length) { const k = b.toString("latin1", p, p + 4), n = b.readUInt32LE(p + 4); if (k === "fmt ") kan = b.readUInt16LE(p + 10); if (k === "data") { v = b.subarray(p + 8, Math.min(b.length, p + 8 + n)); break; } p += 8 + n + (n & 1); } const o = new Float64Array(Math.floor(v.length / 2 / kan)); for (let i = 0; i < o.length; i++) { let t = 0; for (let c = 0; c < kan; c++) t += v.readInt16LE((i * kan + c) * 2); o[i] = t / kan / 32768; } return o; }
const KAYNAK = { yer: "yer_kaynak_1", tas: "tas_kaynak_1", tas2: "tas_kaynak_2", tahta: "tahta_kaynak_1", govde: "govde_kaynak_1", yigin: "govde_kaynak_2_dokulme", demir: "govde_kaynak_3_darbe", ot: "ot_kaynak_1" };
// Kaynaktan tek vuruş: t ms dolayındaki en gür anı bulur, başlangıcına kadar geri gider, oradan m ms keser. duz: vuruş arama, düz parça al.
function kes(ad, t, m, { hiz = 1, alt = 0, ust = 0, gir = 0.4, cik = 0.6, duz = false } = {}) {
  const s = HAM[ad] ??= oku(KAYNAK[ad]); let b = ms(t);
  if (!duz) { const n = ms(1), g = i => { let e = 0; for (let j = i; j < i + n; j++) e += (s[j] ?? 0) ** 2; return e; }; let y = b, e = 0; for (let i = Math.max(0, b - ms(18)); i < b + ms(18); i += n >> 2) if (g(i) > e) { e = g(i); y = i; } b = y; while (b > y - ms(5) && b > 0 && g(b) > e * 0.02) b -= n >> 2; }
  let o = bos(m); for (let i = 0; i < o.length; i++) { const x = b + i * hiz, j = Math.floor(x); if (j + 1 >= s.length) break; o[i] = s[j] + (s[j + 1] - s[j]) * (x - j); }
  if (alt) o = suz(o, "tiz", alt); if (ust) o = suz(o, "pes", ust); const son = m * (1 - cik);
  return zarfla(o, t => Math.min(1, t / gir) * (t > son ? Math.cos(Math.PI / 2 * (t - son) / (m - son)) ** 2 : 1));
}
const tik = (f, sonus, z) => zarfla(suz(gurultu(40, z), "tiz", f), t => Math.min(1, t / 0.15) * Math.exp(-t / sonus));                 // ilk çatlak
const agirlik = (m, f, sonus, z, Q = 0.75) => zarfla(suz(suz(suz(gurultu(m + 40, z), "bant", f, Q), "pes", f * 2.4), "tiz", 48).slice(ms(40)), t => Math.min(1, t / 1.2) * Math.exp(-t / sonus));   // alt gövde: gürültü, davul gibi tınlamaz
// Parçalar: sıklık ve düzey giderek düşer; iri parça önce, küçük (hızlı çalınan) sonra. parca = [kaynak, ms, uzunluk, alt kesim]
function dokul(m, z, { bas, son, adet, parca, d, dus, hiz: [h1, h2], us = 1.5, agir = 0 }) {
  const o = bos(m); let once = -1;
  for (let i = 0; i < adet; i++) {
    const u = adet > 1 ? kis((i + (i && i < adet - 1 ? (z() - 0.5) * 0.7 : 0)) / (adet - 1), 0, 1) : 0, t = bas + (son - bas) * u ** us; let k; do k = Math.floor(z() * parca.length); while (k === once && parca.length > 1); once = k;
    const [ad, yer, uz, alt] = parca[k], h = (h1 + (h2 - h1) * u) * (0.9 + 0.2 * z()), e = d - dus * u - (i ? z() * 4 : 0), ekle = (s, d) => { s = duzey(s, d); const b = ms(t); for (let j = 0; j < s.length && b + j < o.length; j++) o[b + j] += s[j]; };
    ekle(suz(kes(ad, yer, uz / h, { hiz: h, alt }), "tiz", alt), e); if (i < agir) ekle(agirlik(90, 170 + 90 * z(), 13, z, 0.5), e - 3);   // kaynağın pes tınısı davul gibi kayıyor: kesilir, yerine tınısız ağırlık
  }
  return o;
}
// Serpinti: kaynağın dökülen uzun parçası, altı kesik ve zarflı; parçaların arasını doldurur
const serpinti = (ad, t, m, d, sonus, o = {}) => duzey(zarfla(kes(ad, t, m, { duz: true, gir: 8, cik: 0.5, alt: 500, ...o }), t => Math.exp(-t / sonus)), d);
function kul(m, z, f = 4200) { const o = suz(suz(gurultu(m, z), "bant", f, 0.6), "tiz", 1800), g = Array.from({ length: 80 }, () => 0.35 + z() ** 2); return zarfla(o, t => { const i = t / 13, j = Math.floor(i), k = i - j, u = t / m; return (g[j] + (g[j + 1] - g[j]) * k) * Math.sin(Math.PI * Math.min(1, u) ** 0.6) ** 1.2; }); }   // yere inen kül

// ---------- son işlem
function kAgirlik(s) {
  const bq = (s, b0, b1, b2, a1, a2) => { let x1 = 0, x2 = 0, y1 = 0, y2 = 0; return s.map(x => { const y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y; return y; }); };
  let K = Math.tan(Math.PI * 1681.974450955533 / R), Q = 0.7071752369554196, Vh = dB(3.999843853973347), Vb = Vh ** 0.4996667741545416, a0 = 1 + K / Q + K * K; s = bq(s, (Vh + Vb * K / Q + K * K) / a0, 2 * (K * K - Vh) / a0, (Vh - Vb * K / Q + K * K) / a0, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0);
  K = Math.tan(Math.PI * 38.13547087602444 / R); Q = 0.5003270373238773; a0 = 1 + K / Q + K * K; return bq(s, 1, -2, 1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0);
}
const gurluk = s => { const k = kAgirlik(karistir(s.length / R * 1000 + 100, [s])), n = ms(100); let e = 0; for (let i = 0; i + n <= k.length; i += n >> 2) { let t = 0; for (let j = i; j < i + n; j++) t += k[j] * k[j]; e = Math.max(e, t / n); } return 10 * Math.log10(e || 1e-12); };
function bitir(s, hedef, tavan) {
  const T = dB(tavan), D = dB(tavan - 7), yumusat = x => { const a = Math.abs(x); return a <= D ? x : Math.sign(x) * (D + (T - D) * Math.tanh((a - D) / (T - D))); };
  s = suz(s, "tiz", 38); let e = 0, n = s.length; for (const x of s) e = Math.max(e, Math.abs(x)); while (n > ms(60) && Math.abs(s[n - 1]) < e * 0.003) n--; s = s.slice(0, n); const c = Math.min(ms(40), n >> 2); for (let i = 0; i < c; i++) s[n - 1 - i] *= 0.5 - 0.5 * Math.cos(Math.PI * i / c); for (let i = 0; i < 6; i++) s[i] *= i / 6;
  let k = 1, o = s; for (let i = 0; i < 12; i++) { k *= dB(hedef - gurluk(o)); o = s.map(x => yumusat(x * k)); } return o;
}
function yaz(yol, s) { const b = Buffer.alloc(44 + s.length * 2); b.write("RIFF", 0); b.writeUInt32LE(36 + s.length * 2, 4); b.write("WAVEfmt ", 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(R, 24); b.writeUInt32LE(R * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write("data", 36); b.writeUInt32LE(s.length * 2, 40); s.forEach((x, i) => b.writeInt16LE(Math.round(kis(x, -1, 1) * 32767), 44 + i * 2)); fs.mkdirSync(path.dirname(yol), { recursive: true }); fs.writeFileSync(yol, b); }

// ---------- parça havuzları
const TOPRAK = [["yer", 480, 60, 300], ["yer", 550, 80, 260], ["yer", 720, 60, 320], ["yer", 780, 50, 320], ["tas", 670, 60, 280], ["tas", 940, 80, 300]];
const KAYA = [["tas", 160, 90, 220], ["tas", 590, 70, 280], ["tas", 670, 70, 240], ["tas", 940, 90, 260], ["yer", 550, 90, 240], ["yer", 780, 60, 280]];
const ODUN = [["tahta", 560, 55, 250], ["tahta", 620, 70, 220], ["tahta", 820, 60, 250], ["tahta", 1270, 50, 300], ["tahta", 1420, 50, 300], ["tahta", 360, 45, 300]];
const ZIRH = [["demir", 320, 55, 300], ["demir", 500, 60, 300], ["demir", 655, 80, 250], ["demir", 860, 80, 250], ["demir", 1040, 90, 250], ["demir", 640, 45, 400]];

const SAP = [["tahta", 1270, 22, 1100], ["tahta", 1420, 20, 1200], ["tahta", 560, 20, 1100], ["ot", 1009, 16, 1300]];   // kuru ot sapı: çok kısa, gövdesiz

// ---------- sesler: [gürlük hedefi, tepe tavanı, tarif]
const SES = {
  yer: [-11.5, -4, 2, (c, z) => karistir(900,
    [duzey(tik(2600, 3, z), -11)],
    [duzey(kes("yer", [550, 130][c], 70, { hiz: [1.05, 1.15][c], alt: 500 }), [-4, -6][c])],           // çatırtı
    [duzey(kes("tas", [160, 60][c], 75, { hiz: [0.95, 1.1][c], alt: 350, ust: 6000 }), [-10, -8][c])],         // yarılma
    [duzey(kes("yer", [130, 320][c], 90, { hiz: [0.95, 1.2][c], alt: [170, 240][c] }), [-8, -6][c])],                             // ağır vuruş
    [duzey(agirlik(170, [105, 125][c], 27, z, 0.5), -5)],
    [dokul(780, z, { bas: 0, son: [640, 600][c], adet: [13, 15][c], parca: TOPRAK, d: -11, dus: 10, hiz: [0.85, 1.5], agir: 4 }), 120],
    [serpinti("yer", [560, 830][c], 740, -19, 420, { alt: 600, ust: 3200 }), 122], [serpinti("tas", [300, 420][c], 560, -21, 260, { alt: 700, ust: 3200 }), 124])],   // üstü kesik: tizde düşmanın demiri duyulsun
  govde: [-13.5, -5, 3, (c, z) => karistir(900,
    [duzey(tik(3200, 2.5, z), -14)],
    [duzey(kes("demir", 190, 80, { hiz: [0.88, 0.78, 0.97][c], alt: 130, ust: 7500 }), -7.5)],                           // ezilen demir
    [duzey(kes("govde", [140, 230, 140][c], 60, { hiz: [0.9, 1, 0.75][c], ust: 7000 }), -11.5)],          // kırılan kemik
    [duzey(kes("tahta", [310, 230, 360][c], 45, { hiz: [1.35, 1.5, 1.2][c], alt: 700 }), -13), 6],     // kemik çatırtısı: kuru, tok
    [duzey(agirlik(150, [140, 165, 125][c], 18, z, 0.5), -14.5)],
    [serpinti("yigin", 1150, 130, -31, 200, { alt: 900 }), 40],                                        // nefes kopuk durmasın
    [dokul(760, z, { bas: 0, son: [520, 470, 560][c], adet: [9, 11, 8][c], parca: ZIRH, d: -8, dus: 7, hiz: [0.72, 1.1], us: 1.25, agir: 2 }), 120],
    [dokul(700, z, { bas: 0, son: 420, adet: [6, 5, 7][c], parca: ODUN, d: -16, dus: 10, hiz: [1.5, 1.9] }), 138],                            // kemik parçaları
    [serpinti("yigin", [500, 760, 900][c], 480, -20, 190, { alt: 600, ust: 6500 }), 122],
    [duzey(kul(560, z, [4200, 3700, 4700][c]), -25), 335])],
  tas: [-10.5, -2.5, 2, (c, z) => karistir(1200,
    [duzey(tik(2200, 3.5, z), -10)],
    [duzey(kes("tas", 60, [120, 110][c], { hiz: [0.95, 1.06][c], cik: 0.75, alt: 110 }), -4)],
    [duzey(kes("yer", [130, 550][c], 80, { hiz: [1.1, 0.9][c], alt: 300 }), -7)],
    [duzey(agirlik(200, [105, 120][c], 32, z, 0.45), -6)],
    [serpinti("tas", [165, 200][c], 560, -9, 170, { alt: 200, gir: 4 }), 50],                       // ufalanma hemen başlar
    [dokul(1130, z, { bas: 0, son: [900, 860][c], adet: [15, 17][c], parca: KAYA, d: -8, dus: 11, hiz: [0.7, 1.25], us: 1.35, agir: 7 }), 60],   // iri bloklar yuvarlanır
    [serpinti("yer", 830, 960, -22, 500, { alt: 700 }), 200])],
  tahta: [-13, -3, 3, (c, z) => karistir(600,
    [duzey(tik(2800, 2, z), -12)],
    [duzey(kes("tahta", [310, 230, 360][c], 60, { hiz: [1, 1.05, 0.85][c] }), -4)],                   // ana kırık
    [duzey(kes("tahta", [230, 360, 310][c], 45, { hiz: [1.2, 1.1, 1.3][c], alt: 400 }), -8), [21, 27, 17][c]],   // ikinci lif
    [duzey(kes("tahta", [360, 310, 230][c], 40, { hiz: [1.4, 1.5, 1.25][c], alt: 600 }), -11), [44, 58, 38][c]],
    [duzey(agirlik(140, [150, 165, 135][c], 22, z, 0.5), [-4.5, -4, -6][c])],
    [dokul(560, z, { bas: 0, son: [430, 380, 460][c], adet: [10, 9, 12][c], parca: ODUN, d: -11, dus: 11, hiz: [0.95, 1.6], agir: 2 }), [62, 78, 55][c]],
    [serpinti("tahta", [560, 820, 1000][c], 520, -21, 260), 45])],
  kiymik: [-17, -5, 2, (c, z) => karistir(350,
    [duzey(tik(3500, 1.5, z), -9)],
    [duzey(c ? kes("tahta", 360, 45, { hiz: 1.45, alt: 350 }) : kes("yer", 550, 50, { hiz: 1.35, alt: 250 }), -5)],       // 1 taş, 2 tahta
    [duzey(agirlik(70, 180, 11, z, 0.5), [-11, -7][c])],
    [dokul(320, z, { bas: 0, son: 230, adet: [8, 7][c], parca: c ? ODUN : TOPRAK, d: -13, dus: 14, hiz: [1.5, 2.1] }), 28])],
  firla: [-14, -3.5, 2, (c, z) => karistir(400,
    [duzey(tik(2400, 2.5, z), -12)],
    [duzey(kes("tas", [160, 60][c], 60, { hiz: [1.1, 1.35][c], alt: 220 }), [-6, -4][c])],                // taştan kopuş
    [duzey(kes("yer", [130, 550][c], 60, { hiz: [1.1, 1.2][c], alt: 250 }), -9), [0, 34][c]],
    [duzey(agirlik(110, [135, 175][c], [18, 13][c], z, 0.5), -8)],
    [duzey(zarfla(suz(suz(gurultu(330, z), "bant", t => [360 + 1250 * (1 - Math.exp(-t / 110)), 600 + 2300 * (t / 230) ** 1.5][c], [1, 1.3][c]), "tiz", 280), t => c ? Math.min(1, t / 130) ** 2 * Math.exp(-Math.max(0, t - 130) / 42) : Math.sin(Math.PI * kis(t / 325, 0, 1) ** 0.55) ** 1.6), [-13, -11][c]), [12, 30][c]],   // hızla yükselen hava
    [dokul(340, z, { bas: 0, son: [250, 200][c], adet: [5, 9][c], parca: TOPRAK, d: -16, dus: 8, hiz: [1.3, 1.9] }), [70, 52][c]])],
};
// 2. sürüm (`node kirilma.mjs "" 2`): yapay dinleyici 1. sürümün dökülmesini "hışırtı, yırtılan kâğıt" diye duydu. Ölçü: ham taşta dökülmenin merkezi 525 Hz, 1. sürümde 1258.
// Parçalar kalın kesilir (gövde kalır, 90-140 Hz'deki çınlama yine süzülür), daha ağır çalınır, seyrek ve ayrı düşer; sürekli serpinti kısılır. tahta, kiymik, firla aynıdır.
const KALIN = (h, f) => h.map(([a, t, uz, alt]) => [a, t, Math.round(uz * 1.25), Math.min(alt, f)]);
if (SURUM >= "2") Object.assign(SES, {
  yer: [-11.5, -4, 2, (c, z) => karistir(900,
    [duzey(tik(2600, 3, z), -13)],
    [duzey(kes("yer", [550, 130][c], 75, { hiz: [0.92, 1][c], alt: 260 }), [-5, -6][c])],
    [duzey(kes("tas", [160, 60][c], 85, { hiz: [0.85, 0.95][c], alt: [200, 330][c], ust: 4500 }), [-8, -7][c])],
    [duzey(kes("yer", [130, 320][c], 100, { hiz: [0.9, 1.05][c], alt: [170, 260][c] }), [-6, -6][c])],
    [duzey(agirlik(190, [105, 125][c], 27, z, 0.4), -4.5)],
    [suz(dokul(780, z, { bas: 0, son: [600, 560][c], adet: [8, 9][c], parca: KALIN(TOPRAK, 165), d: -8.5, dus: 9, hiz: [0.72, 1.1], us: 1.25, agir: 6 }), "pes", 2600), 120],
    [serpinti("yer", [560, 830][c], 700, -27, 380, { alt: 300, ust: 2200 }), 122])],
  tas: [-10.5, -2.5, 2, (c, z) => karistir(1200,
    [duzey(tik(2200, 3, z), -14)],
    [duzey(kes("tas", 60, [130, 120][c], { hiz: [0.95, 0.94][c], cik: 0.75, alt: [150, 110][c] }), [-4.5, -3.5][c])],
    [duzey(kes("yer", [130, 550][c], 90, { hiz: [0.95, 0.85][c], alt: 200 }), -6.5)],
    [duzey(agirlik(220, [105, 120][c], 30, z, 0.4), -6)],
    [serpinti("tas", [165, 200][c], 420, -12, 110, { alt: 140, ust: 4000, gir: 4 }), 50],
    [suz(dokul(1130, z, { bas: 0, son: [880, 840][c], adet: [10, 11][c], parca: KALIN(KAYA, 160), d: -6, dus: 10, hiz: [0.6, 0.95], us: 1.25, agir: 8 }), "pes", 3000), 60],
    [serpinti("yer", 830, 900, -29, 420, { alt: 350, ust: 2500 }), 200])],
  govde: [-13.5, -5, 3, (c, z) => karistir(900,
    [duzey(tik(3200, 2, z), -17)],
    [duzey(kes("demir", 190, 95, { hiz: [0.76, 0.68, 0.84][c], alt: [110, 110, 190][c], ust: 6000 }), -6.5)],
    [duzey(kes("govde", [140, 230, 140][c], 65, { hiz: [0.8, 0.9, 0.7][c], ust: 5000 }), -11)],
    [duzey(kes("tahta", [310, 230, 360][c], 55, { hiz: [1.05, 1.15, 0.95][c], alt: 350 }), -11), 6],
    [duzey(agirlik(160, [140, 165, 145][c], 22, z, 0.4), -11)],
    [dokul(760, z, { bas: 0, son: [540, 500, 580][c], adet: [6, 7, 6][c], parca: KALIN(ZIRH, 200), d: -7, dus: 7, hiz: [0.55, 0.82], us: 1.2, agir: 5 }), 120],
    [dokul(700, z, { bas: 0, son: 420, adet: [4, 4, 5][c], parca: KALIN(ODUN, 220), d: -13, dus: 9, hiz: [1, 1.35], agir: 2 }), 145],
    [serpinti("yigin", [500, 760, 900][c], 420, -29, 160, { alt: 400, ust: 4000 }), 122],
    [duzey(kul(480, z, [2600, 2300, 2900][c]), -31), 380])],
});
// 3. sürüm (`node kirilma.mjs "" 3`): taş ve tahtanın vuruşu sönmüyordu (ilk 20 ms ile 80-100 ms arası yalnız 4-8 dB), "yırtılma" bundan duyuluyordu.
// Tek kısa darbe, 20-40 ms nefes, sonra araları açılan, sesi azalan ayrı parçalar. Taş yeni kaynaktan (tas_kaynak_2: granite balyoz). yer, govde, kiymik 2. sürümle aynıdır.
const TOK = [["tas2", 835], ["tas2", 1196], ["tas2", 1313], ["yer", 326]], KURU = [["tas2", 712], ["yer", 552], ["tas2", 385], ["tas", 750]];
// Tek tek düşen iri taş: [ms, dB, hız]; her biri tok gövde + kuru taş teması
function taslar(m, z, liste) { return karistir(m, ...liste.flatMap(([t, e, h], i) => { const [a, y] = TOK[i % 4], [b, w] = KURU[(i * 3 + 1) % 4];
  return [[duzey(kes(a, y, 130, { hiz: h, alt: 150, ust: 3500, cik: 0.8 }), e - 2), t], [duzey(kes(b, w, 60, { hiz: h * 0.95, alt: 260, ust: 4500, cik: 0.8 }), e - 1), t], [duzey(agirlik(90, 190 + 80 * z(), 13, z, 0.4), e - 5), t]]; })); }
if (SURUM >= "3") Object.assign(SES, {
  tas: [-12.5, -1.5, 2, (c, z) => karistir(1200,
    [duzey(tik(2000, 2, z), -9)],
    [duzey(kes("tas2", 62, 130, { hiz: [1, 0.88][c], alt: [115, 150][c], cik: 0.8 }), -3)],
    [duzey(kes("yer", [134, 552][c], 70, { hiz: [1, 0.85][c], alt: 300, cik: 0.85 }), -6)],
    [duzey(agirlik(240, [92, 100][c], [46, 44][c], z, 0.35), -7)],
    [serpinti("tas2", 75, 900, -27, 700, { hiz: [0.95, 0.85][c], alt: 260, ust: 4000 }), 14],   // kaynağın kendi kuyruğu: aralar kopuk durmasın
    [taslar(1050, z, [[[0, -8, 0.95], [78, -10, 1.05], [182, -11.5, 0.9], [325, -15, 1.1], [520, -18, 1], [765, -23, 1.15]],
      [[0, -9, 0.88], [98, -10.5, 1], [232, -13, 0.95], [415, -16.5, 1.08], [670, -21, 1.02]]][c]), [142, 146][c]])],
  // Tahta ham kayda yakın: vuruş söner, 100 ms'de kaynağın kendi kırılması gelir. Parça parça dizilen hâli dinleyici "kâğıt" diye duydu.
  tahta: [-14, -2, 3, (c, z) => karistir(600,
    [duzey(kes("tahta", [310, 230, 360][c], 88, { hiz: [1, 1, 0.92][c], cik: 0.75 }), -3)],
    [duzey(agirlik(140, [150, 165, 135][c], 19, z, 0.5), -8)],
    [duzey(kes("tahta", [352, 300, 352][c], 430, { duz: true, hiz: [1, 1.04, 0.92][c], gir: 2, cik: 0.4 }), -7), 100])],
  firla: [-14, -3.5, 2, (c, z) => karistir(400,
    [duzey(tik(2400, 2.5, z), -12)],
    [duzey(kes("tas", [160, 60][c], 60, { hiz: [1.1, 1.35][c], alt: 220 }), [-6, -4][c])],                // taştan kopuş
    [duzey(kes("yer", [130, 550][c], 60, { hiz: [1.1, 1.2][c], alt: 250 }), -9), [0, 34][c]],
    [duzey(agirlik(110, [135, 175][c], [18, 13][c], z, 0.5), -8)],
    [duzey(zarfla(suz(suz(gurultu(330, z), "bant", t => [360 + 1250 * (1 - Math.exp(-t / 85)), 600 + 2300 * (t / 230) ** 1.5][c], [1, 1.3][c]), "tiz", 280), t => c ? Math.min(1, t / 130) ** 2 * Math.exp(-Math.max(0, t - 130) / 42) : Math.sin(Math.PI * kis(t / 270, 0, 1) ** 0.55) ** 1.6), [-13, -11][c]), [72, 30][c]],   // hızla yükselen hava
    [dokul(340, z, { bas: 0, son: [250, 200][c], adet: [5, 9][c], parca: TOPRAK, d: -16, dus: 8, hiz: [1.3, 1.9] }), [118, 52][c]])],   // hava vuruş söndükten sonra yükselir
  // Kılıç kuru otu biçer: yumuşak hışırtı + birkaç ince sap çıtı. Dakikada onlarca kez çalar: kısa (en çok 220 ms), savurmadan 3 dB kısık (savurma -24), tizi kesik.
  ot: [-27, -17, 3, (c, z) => karistir(210,
    [duzey(kes("ot", [903, 1009, 1072][c], 14, { hiz: [1, 0.9, 0.85][c], alt: 900, ust: 7000, gir: 1.2 }), [-13, -11, -13][c])],                             // ilk sap
    [duzey(zarfla(kes("ot", [903, 1009, 1072][c], [205, 190, 170][c], { hiz: [0.95, 0.86, 1.06][c], alt: 480, ust: 6500, gir: 2.5, cik: 0.7 }), t => Math.exp(-t / [95, 85, 75][c])), -6)],
    [suz(dokul(150, z, { bas: 0, son: [105, 92, 80][c], adet: [5, 4, 4][c], parca: SAP, d: -12, dus: 9, hiz: [1.7, 2.3], us: 1.15 }), "pes", 6500), [13, 17, 11][c]])],
});
const TERS = new Set(SURUM >= "2" ? [] : ["govde_1", "govde_2"]);   // dalga yönü ters: duyulmaz, kılıçla üst üste binen tepeyi düşürür
fs.mkdirSync(CIKIS, { recursive: true });
Object.entries(SES).forEach(([ad, [hedef, tavan, adet, f]], i) => { for (let c = 0; c < adet; c++) {
  let s, n = 0; do s = bitir(f(c, zar(500 + i * 40 + c + 1000 * n)), hedef, tavan); while (enGur(s)[1] > ms(7) && ++n < 40);          // gürültü rastgele: en gür an ilk 10 ms'ye düşene dek
  const y = TERS.has(`${ad}_${c + 1}`) ? -1 : 1; yaz(path.join(CIKIS, `${ad}_${c + 1}.wav`), s.map(x => x * y)); if (n) console.log(ad, c + 1, "zar", n);
} });
console.log(fs.readdirSync(CIKIS).length, "dosya ->", CIKIS);
// Gerçek an: üç çakış. Üst üste binince tepe -1 dB'yi aşmasın diye kısma (dB); gövde 15 ms geç: darbeler üst üste yığılmaz, daha gür kalır
const KISMA = { cakis: -8, isabet: -12, yer: -3, govde: -5 }, GECIK = { govde: 15 };
const dosya = y => { const b = fs.readFileSync(y); return Float64Array.from({ length: (b.length - 44) >> 1 }, (_, i) => b.readInt16LE(44 + i * 2) / 32768); };
const an = (c, h, y, g) => [["cakis", c], ["isabet", h], ["yer", y], ["govde", g]].map(([ad, no]) => [dosya(path.join(ad === "yer" || ad === "govde" ? CIKIS : path.join(KOK, "..", "setler", "set_4"), `${ad}_${no}.wav`)).map(x => x * dB(KISMA[ad])), GECIK[ad] ?? 0]);
const uc = [[1, 1, 1, 1], [2, 2, 2, 2], [1, 3, 1, 3]].flatMap((v, i) => an(...v).map(([s, b]) => [s, b + 100 + i * 1100]));
yaz(path.join(CIKIS, "birlikte.wav"), karistir(3350, ...uc));
export { kes, SES };
