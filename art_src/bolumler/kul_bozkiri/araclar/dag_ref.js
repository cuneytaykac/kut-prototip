// node dag_ref.js : yalnız demir dağ, saydam (dag_ref.png). Biçimi onaylı dag.js'den okunur, orası değişmez. Ardından: python ref_yap.py
const fs = require('fs'), path = require('path'), Module = require('module');
const KOK = path.join(__dirname, '../../../..'), ON = path.join(KOK, 'design/ui/preview/kul_bozkiri/araclar');
const Q = require(path.join(ON, 'hacim.js'));
const { noise, kis, R, karis, mlz, MZ: M, boya, pngYaz } = Q;

// Dağı aşan ince demir ipler referansta çizilmez: model onları köprüye çeviriyor, kodla geri konacak.
const dag = (() => {
  const f = path.join(ON, 'dag.js'), m = new Module(f, null);
  m.filename = f; m.paths = Module._nodeModulePaths(ON);
  m._compile(fs.readFileSync(f, 'utf8').replace(/const IPL=\[\[.*\]\];/, 'const IPL=[];'), f);
  return m.exports.dag;
})();

const W = 1280, H = 720, OLC = 3 / 5;           // OLC: 1080p pikseli -> ref pikseli
const UF = Math.round(824 * OLC);               // ufuk
const DAG_X = 768, DAG_S = Math.round(212 * OLC);
const d = new Uint8ClampedArray(W * H * 4);
const koy = (x, y, c) => { if (x < 0 || y < 0 || x >= W || y >= H) return; const i = (y * W + x) * 4; d[i] = c[0]; d[i + 1] = c[1]; d[i + 2] = c[2]; d[i + 3] = 255; };
const al = (x, y) => { const i = (y * W + x) * 4; return [d[i], d[i + 1], d[i + 2]]; };

function dagCiz() {
  const s = DAG_S, m = dag(s);
  const mz = {
    [M.DEMIR]: mlz(['#1b2f3d', '#223b4b', '#2d4959', '#3b5866', '#4c6770'], ['#566b6b', '#7d7c5e', '#ae9a60', '#e2c983'], '#f8e4a4'),
    [M.SUS]: mlz(['#6d7458', '#9b8f5c', '#c6ab68'], ['#dcc27a', '#f0d996', '#fbedb8'], '#fdf2c4'),
    [M.IS]: mlz(['#22383f', '#2e4a4e', '#405a56', '#586f60'], ['#707554', '#a4925c', '#dac073', '#f8e4a2'], '#fbecb4'),
  };
  const b = boya(m, { L: [.04, .5, -.55], mlz: mz, rim: 1, rimEsik: s * .05, gur: .25, golge: 90, ort: .36, dg: .62, dolgu: [-.55, .45, .35],
    lamba: [{ x: m.ic.orta[0], y: m.ic.orta[1], z: .13 * s, r: .24 * s, g: 1.05 }, { x: m.ic.ust[0], y: m.ic.ust[1], z: .1 * s, r: .18 * s, g: 1.2 }],
    aoR: [2, s * .03 + 1, s * .07], tx: DAG_X - m.ox | 0 });
  const X0 = DAG_X - b.ox | 0, Y0 = UF + 3 - b.oy | 0, pus = R('#dcc48a');
  for (let j = 0; j < b.h; j++) for (let i = 0; i < b.w; i++) {
    const q = (j * b.w + i) * 4; if (!b.d[q + 3]) continue;
    const x = X0 + i, y = Y0 + j, t = kis((y - (UF - s * .72)) / (s * .72));       // dibe doğru pusa karışır: uzaklık
    const a = Math.round((.10 + .56 * Math.pow(t, 1.5) + (noise(x / 26, y / 4, 12) - .5) * .06) * 14) / 14;
    koy(x, y, karis([b.d[q], b.d[q + 1], b.d[q + 2]], pus, a));
  }
}

// Renk sayısını indirir (yakın renkler birleşir): yüklenecek kopya küçülür, bantlar temizlenir.
function indir(n, icinde) {
  const say = new Map();
  for (let i = 0; i < W * H; i++) { if (!icinde(i)) continue; const k = d[i * 4] << 16 | d[i * 4 + 1] << 8 | d[i * 4 + 2]; say.set(k, (say.get(k) || 0) + 1); }
  let P = [...say].map(([k, c]) => [k >> 16, k >> 8 & 255, k & 255, c]);
  let M2 = P.slice().sort((a, b) => b[3] - a[3]).filter((c, i, L) => L.slice(0, i).every(o => Math.abs(o[0] - c[0]) + Math.abs(o[1] - c[1]) + Math.abs(o[2] - c[2]) > (n > 40 ? 2 : 7))).slice(0, n).map(c => c.slice(0, 3));
  const yakin = c => { let e = 0, m = 1e9; M2.forEach((o, i) => { const q = 2 * (o[0] - c[0]) ** 2 + 4 * (o[1] - c[1]) ** 2 + 3 * (o[2] - c[2]) ** 2; if (q < m) { m = q; e = i; } }); return e; };
  for (let k = 0; k < 14; k++) { const T = M2.map(() => [0, 0, 0, 0]); for (const c of P) { const t = T[yakin(c)]; for (let j = 0; j < 3; j++) t[j] += c[j] * c[3]; t[3] += c[3]; } M2 = M2.map((o, i) => T[i][3] ? T[i].slice(0, 3).map(v => v / T[i][3]) : o); }
  const kart = new Map(P.map(c => [c[0] << 16 | c[1] << 8 | c[2], M2[yakin(c)]]));
  for (let i = 0; i < W * H; i++) { if (!icinde(i)) continue; const c = kart.get(d[i * 4] << 16 | d[i * 4 + 1] << 8 | d[i * 4 + 2]); for (let j = 0; j < 3; j++) d[i * 4 + j] = c[j]; }
}

dagCiz(); indir(20, i => d[i * 4 + 3] === 255);
pngYaz(path.join(__dirname, 'dag_ref.png'), W, H, d);
