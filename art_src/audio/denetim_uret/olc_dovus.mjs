// Dövüş seslerinin ölçüsü: dosyanın kendisi ve oyunda çaldığı düzey. Çalıştırma: node olc_dovus.mjs [klasör]. Klasör verilmezse oyundakiler.
import fs from "node:fs"; import path from "node:path"; import { fileURLToPath } from "node:url"; import { oku, gurluk } from "../kirilma_uret/nesne.mjs";
const KOK = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../.."), R = 44100, N = 65536, db = x => 10 * Math.log10(x + 1e-14);
// Oyundaki düzeyler: data/player_sword_sounds.tres, player_parry*.tres, trial/smash_sounds.tres, steppe_feel.tres, boar.tscn, slam_entrance.gd
export const OYUN = { "audio/sword/savurma": 0, "audio/sword/isabet": 0, "audio/sword/hazirlik": 0, "audio/sword/inis": 0, "audio/sword/cakis": 0, "trial/parry_swing": -20, "trial/parry_hard": -4, "trial/parry": -4, "trial/hit_white": -4,
  "audio/heavy/balta_yer": 0, "audio/heavy/domuz_duvar": 0, "audio/heavy/can_gitti": 0, "audio/heavy/dusman_kul": 0, "audio/heavy/gok_in": 0,
  "audio/smash/yer": -3, "audio/smash/govde": -5, "audio/smash/kiymik": 0, "audio/smash/kaya": -13, "audio/smash/firla": 0, "audio/smash/ot": 0, "audio/smash/kir_iri_tas": 0, "audio/smash/kir_yassi_tas": 0, "audio/smash/kir_dik_tas": 0, "audio/smash/kir_teker": 0, "audio/smash/kir_direk": 0, "audio/smash/kir_perde": 0 };
export function fft(re, im) { const n = re.length; for (let i = 1, j = 0; i < n; i++) { let b = n >> 1; for (; j & b; b >>= 1) j ^= b; j ^= b; if (i < j) { [re[i], re[j]] = [re[j], re[i]];[im[i], im[j]] = [im[j], im[i]]; } } for (let L = 2; L <= n; L <<= 1) { const a = -2 * Math.PI / L; for (let i = 0; i < n; i += L) for (let k = 0; k < L / 2; k++) { const c = Math.cos(a * k), s = Math.sin(a * k), u = i + k, v = u + L / 2, x = re[v] * c - im[v] * s, y = re[v] * s + im[v] * c; re[v] = re[u] - x; im[v] = im[u] - y; re[u] += x; im[u] += y; } } }
const rms = (s, a, b) => { let t = 0, n = 0; for (let i = Math.max(0, a * R / 1000 | 0); i < b * R / 1000 && i < s.length; i++) { t += s[i] ** 2; n++; } return db(t / Math.max(1, (b - a) * R / 1000)); };
export function olc(s) {
  const re = new Float64Array(N), im = new Float64Array(N); re.set(s.subarray(0, N)); fft(re, im); const g = i => re[i] ** 2 + im[i] ** 2; let T = 0, M = 0, A = 0, O = 0, H = 0;
  for (let i = Math.ceil(50 * N / R); i < 16000 * N / R; i++) { const p = g(i), q = i * R / N; T += p; M += p * Math.log(q); if (q < 250) A += p; else if (q < 2000) O += p; else H += p; }
  let tini = 0, tf = 0; for (let c = 60; c < 8000; c *= 2 ** (1 / 24)) { let t = 0; for (let i = Math.ceil(c / 2 ** (1 / 24) * N / R); i < c * 2 ** (1 / 24) * N / R; i++) t += g(i); if (t > tini) { tini = t; tf = c; } }
  const tepe = s.reduce((m, x) => Math.max(m, Math.abs(x)), 0); let kir = 0, art = 0; for (const x of s) { if (Math.abs(x) > 0.985) { art++; if (art === 3) kir++; } else art = 0; }
  let duz = 0; art = 1; for (let i = 1; i < s.length; i++) { if (s[i] === s[i - 1] && Math.abs(s[i]) > tepe * 0.7) { art++; if (art === 3) duz++; } else art = 1; }   // tepesi düzleşmiş dalga
  // en gür 10 ms ve ondan sonraki 80-100 ms
  let e = -99, y = 0; for (let t = 0; t < s.length / R * 1000 - 5; t += 2) { const v = rms(s, t, t + 10); if (v > e) { e = v; y = t; } }
  const z = []; for (let t = 0; t < s.length / R * 1000; t += 4) z.push(rms(s, t, t + 4)); const en = Math.max(...z); let k = z.length; while (k && z[k - 1] < en - 35) k--;
  let yk = z.indexOf(en), s20 = yk; while (s20 < z.length && Math.max(...z.slice(s20, s20 + 5)) > en - 20) s20++;
  return { sure: k * 4, tepe: 20 * Math.log10(tepe), ort: rms(s, 0, s.length / R * 1000), L: gurluk(s), eng: y, inis: rms(s, y, y + 20) - rms(s, y + 80, y + 100), s20: (s20 - yk) * 4, merkez: Math.exp(M / T), alt: 100 * A / T, orta: 100 * O / T, ust: 100 * H / T, tini: 100 * tini / T, tf, kir, duz };
}
export const oyundan = ad => { const k = path.join(KOK, "assets", path.dirname(ad)), a = path.basename(ad); return fs.readdirSync(k).filter(f => new RegExp(`^${a}(_\\d+)?\\.wav$`).test(f)).sort().map(f => [f.slice(0, -4), oku(path.join(k, f))]); };
const S = (x, n = 7, d = 0) => (Number.isFinite(x) ? x.toFixed(d) : "-").padStart(n);
if (path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const kl = process.argv[2], l = kl ? fs.readdirSync(kl).filter(f => f.endsWith(".wav")).sort().map(f => [f.slice(0, -4), oku(path.join(kl, f)), 0]) : Object.entries(OYUN).flatMap(([a, d]) => oyundan(a).map(x => [...x, d]));
  console.log("dosya".padEnd(17) + "  süre   tepe    ort gürlük oyunda enGür  iniş 20dB  merkez  alt% orta%  üst%  tını%@Hz  kırp düz");
  for (const [ad, s, d] of l) { const o = olc(s); console.log(ad.padEnd(17) + S(o.sure, 6) + S(o.tepe, 7, 1) + S(o.ort, 7, 1) + S(o.L, 7, 1) + S(o.L + d, 7, 1) + S(o.eng, 6) + S(o.inis, 6, 1) + S(o.s20, 5) + S(o.merkez, 8) + S(o.alt, 6) + S(o.orta, 6) + S(o.ust, 6) + S(o.tini, 7) + ("@" + o.tf.toFixed(0)).padEnd(6) + S(o.kir, 4) + S(o.duz, 4)); }
}
