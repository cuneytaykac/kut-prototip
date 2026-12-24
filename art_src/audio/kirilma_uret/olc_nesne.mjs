// Nesneler birbirinden ayrılıyor mu? Kulak yerine ölçü. Çalıştırma: node olc_nesne.mjs <klasör>
import fs from "node:fs"; import path from "node:path"; import { oku, gurluk } from "./nesne.mjs";
const dir = process.argv[2], R = 44100, N = 65536, db = x => 10 * Math.log10(x + 1e-14), ort = a => a.reduce((x, y) => x + y, 0) / a.length;
function fft(re, im) { const n = re.length; for (let i = 1, j = 0; i < n; i++) { let b = n >> 1; for (; j & b; b >>= 1) j ^= b; j ^= b; if (i < j) { [re[i], re[j]] = [re[j], re[i]];[im[i], im[j]] = [im[j], im[i]]; } } for (let L = 2; L <= n; L <<= 1) { const a = -2 * Math.PI / L; for (let i = 0; i < n; i += L) for (let k = 0; k < L / 2; k++) { const c = Math.cos(a * k), s = Math.sin(a * k), u = i + k, v = u + L / 2, x = re[v] * c - im[v] * s, y = re[v] * s + im[v] * c; re[v] = re[u] - x; im[v] = im[u] - y; re[u] += x; im[u] += y; } } }
export function olc(f) {
  const s = oku(f), re = new Float64Array(N), im = new Float64Array(N); re.set(s.subarray(0, N)); fft(re, im); let T = 0, M = 0, A = 0, H = 0; const g = i => re[i] ** 2 + im[i] ** 2;
  for (let i = Math.ceil(50 * N / R); i < 14000 * N / R; i++) { const p = g(i), q = i * R / N; T += p; M += p * Math.log(q); if (q < 250) A += p; if (q > 2000) H += p; }
  let tini = 0, tf = 0; for (let c = 60; c < 6000; c *= 2 ** (1 / 12)) { let t = 0; for (let i = Math.ceil(c / 2 ** (1 / 12) * N / R); i < c * 2 ** (1 / 12) * N / R; i++) t += g(i); if (t > tini) { tini = t; tf = c; } }
  const n = 176, z = []; for (let i = 0; i + n <= s.length; i += n) { let t = 0; for (let j = i; j < i + n; j++) t += s[j] * s[j]; z.push(db(t / n)); }   // 4 ms
  const en = Math.max(...z); let parca = 0, once = 0; for (let i = 15; i < z.length - 1; i++) if (z[i] > en - 26 && z[i] - Math.min(z[i - 1], z[i - 2], z[i - 3], z[i - 4]) > 6 && i - once > 9) { parca++; once = i; }   // ilk 60 ms'den sonra ayrı vuruş
  let k = z.length; while (k && z[k - 1] < en - 35) k--;
  return { sure: k * 4, merkez: Math.exp(M / T), alt: 100 * A / T, tiz: 100 * H / T, tini: 100 * tini / T, tf, parca, L: gurluk(s), tepe: db(s.reduce((m, x) => Math.max(m, x * x), 0)), bas: s.findIndex(x => Math.abs(x) > Math.sqrt(s.reduce((m, x) => Math.max(m, x * x), 0)) * 0.1) / R * 1000 };
}
const g = {}; for (const f of fs.readdirSync(dir).filter(f => f.endsWith(".wav")).sort()) (g[f.replace(/_\d+\.wav$/, "")] ??= []).push([f, olc(path.join(dir, f))]);
const S = (x, n = 7, d = 0) => x.toFixed(d).padStart(n); console.log("dosya".padEnd(18) + "  süre merkez   alt%   tiz%   tını%@Hz  parça gürlük   tepe  baş(ms)");
for (const [ad, l] of Object.entries(g)) for (const [f, o] of l) console.log(f.padEnd(18) + S(o.sure, 6) + S(o.merkez) + S(o.alt) + S(o.tiz) + S(o.tini) + ("@" + o.tf.toFixed(0)).padEnd(6) + S(o.parca, 4) + S(o.L, 7, 1) + S(o.tepe, 7, 1) + S(o.bas, 7, 1));
// İki nesne ayrı sayılır: şu dört ölçüden en az ikisinde bütün çeşitleri birbirinin dışında kalır ve ortalamaları yeterince uzaktır
const OLCU = { "ağırlık merkezi": [o => Math.log2(o.merkez), 0.45], "süre": [o => Math.log2(Math.max(20, o.sure)), 0.35], "ayrı parça": [o => o.parca, 1.5], "alt gövde": [o => o.alt, 15] }, adlar = Object.keys(g);
console.log("\nikili ayrılık (en az 2 ölçü):"); for (let i = 0; i < adlar.length; i++) for (let j = i + 1; j < adlar.length; j++) {
  const a = g[adlar[i]].map(x => x[1]), b = g[adlar[j]].map(x => x[1]), ay = Object.entries(OLCU).filter(([, [f, e]]) => { const x = a.map(f), y = b.map(f); return Math.abs(ort(x) - ort(y)) >= e && (Math.max(...x) < Math.min(...y) || Math.max(...y) < Math.min(...x)); }).map(x => x[0]);
  console.log(`  ${adlar[i]} / ${adlar[j]}: ${ay.length >= 2 ? "AYRI" : "YAKIN"} (${ay.join(", ") || "hiçbiri"})`); }
