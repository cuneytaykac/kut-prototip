'use strict';
// Ocak haritası. Bütün metinler textContent ile basılır; kayıttan gelen hiçbir şey HTML sayılmaz.
// Bu dosya: dokular, yerleşim, durum, ayrıntı, alt alan. Hareketler hareket.js'te, hepsi gerçek bir olaydan doğar.
const DURUM = { calisiyor: 'Çalışıyor', soruyor: 'Sana soruyor', hata: 'Hata', bilinmiyor: 'Bilinmiyor', bosta: 'Boşta' };
const ADIM = { bitti: 'Bitti', suruyor: 'Sürüyor', bekliyor: 'Bekliyor', bilinmiyor: 'Belirsiz' };
// İlk ada bakılır; ilk uyan öbek alınır, hiçbiri uymazsa Düzen.
const OBEKLER = [
  { ad: 'Arayüz', yon: 1, en: 4, kural: /arayüz|\bui\b|\bux\b|ekran|menü|hud/i },
  { ad: 'Hikâye', yon: 1, en: 2, kural: /senaryo|hikâye|hikaye|kurgu|diyalog/i },
  { ad: 'Oyun', yon: -1, en: 2, kural: /oyna|oyun|dövüş|kod|düşman|boss|bölüm|ses|hareket|karakter/i },
  { ad: 'Düzen', yon: -1, en: 5, kural: /./ },
];
const $ = (k) => document.getElementById(k);
const harita = $('harita'), sahne = $('sahne'), zemin = $('zemin'), hale = $('hale'), yollar = $('yollar'),
  dugumKutu = $('dugumler'), kivilcim = $('kivilcim'), ayrinti = $('ayrinti'), alt = $('alt');
const koyuMu = matchMedia('(prefers-color-scheme: dark)'), azMi = matchMedia('(prefers-reduced-motion: reduce)');

let veri = null, gun = null, fark = 0, sonBasari = 0;
let secili = null, sabit = false, ustZaman = 0, ayrintiIzi = '';
let ocak = { x: 0, y: 0, r: 90, inis: null }, // inis: ocaktan alt alana inen, bitenlerin damarı
  olcu = { W: 0, H: 0, dar: false }, yerIzi = '';
let acildi = 0; // 0: ilk veri bekleniyor, 1: açılış sürüyor, 2: açık
const YAY = 'linear(0, 0.05, 0.17, 0.324, 0.485, 0.635, 0.765, 0.87, 0.948, 1.003, 1.038, 1.057, 1.063, 1.061, 1.055, 1.045, 1.035, 1.025, 1.017, 1.01, 1.004, 1.001, 0.998, 0.997, 1)'; // sönümlü yay, yüzde 6 taşar; ocak.css'teki --yay ile aynı
let biten = [], inisYol = null; // bugün bitenler, en yenisi başta
const dugumler = new Map(); // kimlik -> { e, k, yol, ... }
const obekler = new Map();

// ---------- küçük yardımcılar ----------
function el(ad, sinif, metin) {
  const e = document.createElement(ad);
  if (sinif) e.className = sinif;
  if (metin !== undefined) e.textContent = metin;
  return e;
}
function svg(ad, oz) {
  const e = document.createElementNS('http://www.w3.org/2000/svg', ad);
  for (const [a, d] of Object.entries(oz || {})) e.setAttribute(a, d);
  return e;
}
const yaz = (e, m) => { if (e.textContent !== m) e.textContent = m; };
const simdi = () => Date.now() + fark;
const sinirla = (v, a, b) => Math.min(b, Math.max(a, v));
function sure(ts, t = simdi()) {
  if (!ts) return '';
  const dk = Math.floor(Math.max(0, t - ts) / 60000);
  if (dk < 1) return 'az önce';
  if (dk < 60) return `${dk} dk`;
  const sa = Math.floor(dk / 60);
  if (sa < 24) return dk % 60 && sa < 6 ? `${sa} sa ${dk % 60} dk` : `${sa} sa`;
  return `${Math.floor(sa / 24)} gün`;
}
const kisaSaat = (ts) => new Date(ts).toLocaleTimeString('tr-TR', { hour: '2-digit', minute: '2-digit' });
function saat(ts) {
  if (!ts) return '';
  const t = new Date(ts);
  return t.toDateString() === new Date(simdi()).toDateString() ? kisaSaat(ts)
    : `${t.toLocaleDateString('tr-TR', { day: 'numeric', month: 'short' })} ${kisaSaat(ts)}`;
}
const tohum = (m) => { let h = 2166136261; for (const c of m) h = Math.imul(h ^ c.charCodeAt(0), 16777619); return h >>> 0; };

// ---------- demir, köz ve zemin: hepsi burada hesaplanır, resim dosyası yok ----------
const TABLO = (() => { // sabit tohum: doku her açılışta aynı
  const t = new Float32Array(65536); let s = 20261222;
  for (let i = 0; i < t.length; i++) { s = Math.imul(s ^ (s >>> 15), 2246822519) + 0x9e3779b9 | 0; t[i] = ((s ^ (s >>> 13)) >>> 0) / 4294967296; }
  return t;
})();
const zar = (x, y) => TABLO[((y & 255) << 8) | (x & 255)];
function gurultu(x, y) {
  const X = Math.floor(x), Y = Math.floor(y), u = x - X, v = y - Y, a = u * u * (3 - 2 * u), b = v * v * (3 - 2 * v);
  const p = zar(X, Y), q = zar(X + 1, Y), r = zar(X, Y + 1), s = zar(X + 1, Y + 1);
  return p + (q - p) * a + (r - p) * b + (p - q - r + s) * a * b;
}
const bulut = (x, y) => gurultu(x, y) * .55 + gurultu(x * 2.1 + 9, y * 2.1 + 5) * .3 + gurultu(x * 4.3 + 3, y * 4.3 + 7) * .15;
const uz = [0, 0];
function hucre(x, y) { // en yakın iki çekiç izi / kömür
  const X = Math.floor(x), Y = Math.floor(y); let a = 9, b = 9;
  for (let j = -1; j < 2; j++) for (let i = -1; i < 2; i++) {
    const dx = X + i + .15 + zar(X + i, Y + j) * .7 - x, dy = Y + j + .15 + zar(X + i + 77, Y + j + 31) * .7 - y, d = dx * dx + dy * dy;
    if (d < a) { b = a; a = d; } else if (d < b) b = d;
  }
  uz[0] = Math.sqrt(a); uz[1] = Math.sqrt(b); return uz;
}
const RAMPA = [[0, 0, 0, 0], [.22, 46, 10, 5], [.45, 150, 38, 18], [.62, 214, 72, 28], [.78, 246, 136, 56], [.9, 255, 196, 112], [1, 255, 238, 200]];
const kor = [0, 0, 0];
function sicaklik(t) {
  t = sinirla(t, 0, 1); let i = 1; while (RAMPA[i][0] < t) i++;
  const a = RAMPA[i - 1], b = RAMPA[i], k = (t - a[0]) / (b[0] - a[0]);
  for (let c = 0; c < 3; c++) kor[c] = a[c + 1] + (b[c + 1] - a[c + 1]) * k;
  return kor;
}
function tuval(n, m = n) { const c = document.createElement('canvas'); c.width = n; c.height = m; return c; }

// Dövülmüş demir parçası. Işığı ocağın durduğu yönden alır; "sicak" 0..1, "eski" 0..1 (uzun süredir boşta).
function demir(n, th, aci, sicak, eski) {
  const c = tuval(n), x2 = c.getContext('2d'), im = x2.createImageData(n, n), d = im.data, h = new Float32Array(n * n), ic = new Float32Array(n * n);
  const sx = th % 97, sy = (th >> 8) % 89, koyu = koyuMu.matches;
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
    const u = (x + .5) / n * 2.2 - 1.1, v = (y + .5) / n * 2.2 - 1.1, a = Math.atan2(v, u);
    const r = Math.hypot(u, v) / (.93 + .13 * (gurultu(sx + Math.cos(a) * 1.4 + 5, sy + Math.sin(a) * 1.4 + 5) - .5) * 2), i = y * n + x;
    ic[i] = r;
    if (r < 1) { const w = hucre(u * 2.3 + sx, v * 2.3 + sy); h[i] = Math.sqrt(1 - Math.pow(r, 3)) * .5 + w[0] * w[0] * .17 + bulut(u * 5 + sx, v * 5) * .035; }
  }
  const lx = Math.cos(aci) * .74, ly = Math.sin(aci) * .74, k = n * .42;
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
    const i = y * n + x, r = ic[i]; if (r >= 1) continue;
    const gx = (h[y * n + Math.min(n - 1, x + 1)] - h[y * n + Math.max(0, x - 1)]) * k, gy = (h[Math.min(n - 1, y + 1) * n + x] - h[Math.max(0, y - 1) * n + x]) * k;
    const b = 1 / Math.sqrt(gx * gx + gy * gy + 1), nx = -gx * b, ny = -gy * b;
    const at = Math.max(0, nx * lx + ny * ly + b * .67), gk = Math.max(0, nx * -.45 + ny * -.62 + b * .64);
    const pr = Math.pow(Math.max(0, nx * lx * .55 + ny * ly * .55 + b * .9), 26), pg = Math.pow(Math.max(0, -nx * .3 - ny * .4 + b * .9), 40);
    const doku = .78 + bulut(x * .13 + sx, y * .13 + sy) * .44, es = 1 - eski * (koyu ? .42 : .1), so = 1 - sicak * .75;
    let R = (62 * doku * (at * 1.25 + gk * .5 + .16) + pr * 120 * (1 - eski * .8) + pg * 40) * es * so;
    let G = (70 * doku * (at * .82 + gk * .74 + .17) + pr * 62 * (1 - eski * .8) + pg * 50) * es * so;
    let B = (76 * doku * (at * .6 + gk * .95 + .19) + pr * 34 * (1 - eski * .8) + pg * 60) * es * so;
    if (eski && !koyu) { R += (150 - R) * eski * .45; G += (158 - G) * eski * .45; B += (160 - B) * eski * .45; }
    if (sicak > .02) {
      const pul = bulut(x * .075 + sy, y * .075 + sx), t = sicak * (1.03 - r * r * .46 - Math.max(0, pul - .5) * 1.25 - (h[i] < .5 ? .05 : 0)) * (.86 + at * .2);
      const e = sicaklik(t); R += e[0]; G += e[1]; B += e[2];
    }
    const j = i * 4; d[j] = R; d[j + 1] = G; d[j + 2] = B; d[j + 3] = sinirla((1 - r) * n * .3, 0, 1) * 255;
  }
  x2.putImageData(im, 0, 0); return c;
}

// Ocak: perçinli demir çember içinde kömür yatağı. "yarik" yalnız çatlaklardaki ışığı taşır; hareketli ışık onunla maskelenir.
function ocakCiz(n, guc, yarikli) {
  const taban = tuval(n), k = tuval(n), im = [taban, k].map((c) => c.getContext('2d').createImageData(n, n));
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
    const u = (x + .5) / n * 2.36 - 1.18, v = (y + .5) / n * 2.36 - 1.18, r = Math.hypot(u, v), j = (y * n + x) * 4;
    if (r > 1.16) continue;
    if (r > .82) { // çember
      const w = hucre(u * 5 + 40, v * 5 + 11), t = (r - .99) / .17, e = Math.sqrt(Math.max(0, 1 - t * t)), a = Math.atan2(v, u);
      const pu = Math.cos(a), pv = Math.sin(a), ic = Math.max(0, -t), nx = pu * t + (w[0] - .4) * .35, ny = pv * t + (w[1] - .7) * .3;
      const gk = Math.max(0, -nx * .5 - ny * .7 + e * .55), pa = Math.abs(((a / (Math.PI / 5)) % 1 + 1) % 1 - .5) * .628, pd = Math.hypot(pa * r, r - .99) / .045;
      const L = .2 + gk * .95 + (pd < 1 ? .5 * (1 - pd) - (v * pd > 0 ? .1 : 0) : 0) - (pd > 1 && pd < 1.5 ? .12 : 0), s = ic * ic * guc * 1.15;
      im[0].data.set([58 * L + 205 * s, 70 * L + 78 * s, 78 * L + 28 * s, sinirla((1.16 - r) * n * .3, 0, 1) * 255], j);
      continue;
    }
    const f = (U, V) => { // kömür yığınının yüksekliği: eğri büğrü, irili ufaklı parçalar
      const e1 = (bulut(U * 2.6 + 7, V * 2.6 + 2) - .5) * .5, e2 = (bulut(U * 2.6 + 31, V * 2.6 + 44) - .5) * .5, w = hucre((U + e1) * 3.7 + 13, (V + e2) * 3.7 + 29);
      const bos = w[1] - w[0], q = hucre((U + e2) * 9 + 3, (V + e1) * 9 + 8); return [Math.min(1, bos * 2.3) * .8 + Math.min(1, (q[1] - q[0]) * 2) * .2, bos];
    };
    const a0 = f(u, v), h0 = a0[0], ad = 2.4 / n, nx = (h0 - f(u + ad, v)[0]) / ad * .16, ny = (h0 - f(u, v + ad)[0]) / ad * .16, nb = 1 / Math.sqrt(nx * nx + ny * ny + 1);
    const der = sinirla((.82 - r) * 5, .12, 1), dk = bulut(u * 11 + 3, v * 11 + 1), yama = bulut(u * 1.9 + 20, v * 1.9 + 71), kul = sinirla((dk - .5) * 3, 0, 1) * h0;
    const L = (.16 + Math.max(0, -nx * .5 - ny * .7 + .5) * nb * .75) * (.5 + dk * .7) * der;
    const yer = sinirla(1.22 - r * .95 + (yama - .5) * 1.5, .12, 1.15) * guc, yarik = Math.pow(1 - Math.min(1, a0[1] * 2.1), 2.1);
    const e = sicaklik(yer * (yarik * .78 + (1 - h0) * .26 + .1) * (.75 + dk * .5));
    im[0].data.set([(44 + kul * 60) * L + e[0], (47 + kul * 62) * L + e[1], (50 + kul * 62) * L + e[2], 255], j);
    if (yarikli) im[1].data.set([255, 255, 255, sinirla(yarik * 1.15 - .12 + (1 - h0) * .22, 0, 1) * der * 255], j);
  }
  [taban, k].forEach((c, i) => c.getContext('2d').putImageData(im[i], 0, 0));
  return [taban, k];
}

// Zemin: çekiçle dövülmüş levha, tek ışığı ocak. "ust": bu parçanın haritadaki başlangıç yüksekliği.
const dokuBellek = new Map(); // damarlar değişince doku yeniden hesaplanmasın: haritanın ve alt alanın son dokuları
function levhaDoku(W, H, ust) {
  const koyu = koyuMu.matches, o = W > 1000 ? .62 : .8, w = Math.max(1, Math.round(W * o)), hh = Math.max(1, Math.round(H * o));
  const iz = [W, H, ust, koyu, ocak.x, ocak.y, ocak.r].join(), eski = dokuBellek.get(!ust);
  const ver = (b) => { const c = tuval(w, hh), x = c.getContext('2d'); x.drawImage(b, 0, 0); x.scale(o, o); x.lineCap = 'round'; return [c, x]; };
  if (eski?.iz === iz) return ver(eski.c);
  const c = tuval(w, hh), x2 = c.getContext('2d'), im = x2.createImageData(w, hh), d = im.data, h = new Float32Array(w * hh);
  for (let y = 0; y < hh; y++) for (let x = 0; x < w; x++) {
    const X = x / o, Y = y / o + ust, ex = gurultu(X * .03, Y * .03) * 14, q = hucre((X + ex) / 31 + 5, (Y - ex) / 31 + 9), z = q[0], ke = sinirla((q[1] - z) * 3, 0, 1);
    h[y * w + x] = z * z * 5.2 * (.45 + ke * .55) + bulut(X * .009, Y * .009) * 22 + bulut(X * .06, Y * .06) * 2.4 + gurultu(X * .37, Y * .37) * .5;
  }
  const T = koyu ? [21, 27, 31] : [214, 219, 218];
  for (let y = 0; y < hh; y++) for (let x = 0; x < w; x++) {
    const i = y * w + x, gx = (h[y * w + Math.min(w - 1, x + 1)] - h[y * w + Math.max(0, x - 1)]) * o * .5, gy = (h[Math.min(hh - 1, y + 1) * w + x] - h[Math.max(0, y - 1) * w + x]) * o * .5;
    const dx = ocak.x - x / o, dy = ocak.y - ust - y / o, u = Math.hypot(dx, dy) + 1, b = 1 / Math.sqrt(gx * gx + gy * gy + 1);
    const at = Math.max(0, (-gx * dx / u - gy * dy / u) * 1.15 + .36) * b, du = Math.exp(-Math.pow(u / (ocak.r * 2.9), 1.25)) * 1.05, gk = (gx * .5 + gy * .8) * b;
    const j = i * 4, g = (zar(x * 3 + y, y * 7) - .5) * (koyu ? 3 : 4);
    if (koyu) {
      d[j] = T[0] + at * du * 118 - gk * 12 + g; d[j + 1] = T[1] + at * du * 46 - gk * 14 + g; d[j + 2] = T[2] + at * du * 16 - gk * 15 + g;
    } else {
      const s = -gk * 19 + g; d[j] = T[0] + s + at * du * 34; d[j + 1] = T[1] + s - at * du * 22; d[j + 2] = T[2] + s - at * du * 62;
    }
    d[j + 3] = 255;
  }
  x2.putImageData(im, 0, 0); dokuBellek.set(!ust, { iz, c });
  return ver(c);
}
function olukCiz(x2, yollu) { // damarların zemine oyulmuş yatağı ve ayrılan kılcal çatlaklar
  const koyu = koyuMu.matches;
  const oluk = (ek, renk, y) => { x2.save(); x2.translate(0, y); x2.fillStyle = renk; for (const n of yollu) x2.fill(new Path2D(serit2(n.ince, (t) => 3.1 + ek + 3.2 * Math.pow(1 - t, 3) * (n.dip ?? 1)))); x2.restore(); };
  x2.lineWidth = 1.1; for (const [renk, y] of [[koyu ? '#8fa3ae1a' : '#ffffffc0', 1.1], [koyu ? '#030506b0' : '#5f6b6f80', 0]]) {
    x2.strokeStyle = renk;
    for (const n of yollu) for (let i = 5; i < n.ince.length - 6; i += 7) {
      const z = zar(i * 3 + tohum(n.k.kimlik), i), [X, Y] = n.ince[i], [X1, Y1] = n.ince[i + 1]; if (z < .45) continue;
      let a = Math.atan2(Y1 - Y, X1 - X) + (z > .72 ? 1 : -1) * (.5 + z * .5), px = X, py = Y + y; x2.beginPath(); x2.moveTo(px, py);
      for (let k = 0; k < 5; k++) { a += (zar(i + k * 5, k + 9) - .5) * 1.3; px += Math.cos(a) * 6; py += Math.sin(a) * 6; x2.lineTo(px, py); } x2.stroke();
    }
  }
  oluk(1.6, koyu ? '#7d93a020' : '#ffffffc0', 1.6); oluk(1, koyu ? '#040607a8' : '#6f7b7e80', 0); oluk(-.6, koyu ? '#020304' : '#525e63', 0);
}
function zeminCiz() {
  const { W, H } = olcu, koyu = koyuMu.matches, [c, x2] = levhaDoku(W, H, 0);
  for (const n of dugumler.values()) if (n !== kok()) { // gölge ocağın tersine düşer
    const a = Math.atan2(n.y - ocak.y, n.x - ocak.x);
    for (let i = 5; i >= 0; i--) {
      const m = 6 + i * 11, gx = n.x + Math.cos(a) * m, gy = n.y + Math.sin(a) * m + 2, R = 38 + i * 4, g = x2.createRadialGradient(gx, gy, 6, gx, gy, R), al = Math.round((koyu ? 125 : 62) * Math.pow(1 - i / 6, 1.3)).toString(16).padStart(2, '0');
      g.addColorStop(0, (koyu ? '#000000' : '#3d494d') + al); g.addColorStop(1, (koyu ? '#000000' : '#3d494d') + '00'); x2.fillStyle = g; x2.fillRect(gx - R, gy - R, R * 2, R * 2);
    }
  }
  olukCiz(x2, [...[...dugumler.values()].filter((n) => n.cizgi), ...(ocak.inis ? [ocak.inis] : [])]);
  zemin.width = c.width; zemin.height = c.height; zemin.getContext('2d').drawImage(c, 0, 0); zemin.classList.add('hazir');
}

// ---------- yerleşim: aynı sohbet her açılışta aynı yerde ----------
const kok = () => [...dugumler.values()].find((n) => n.k.rol === 'ana') || null;
const obekBul = (k) => OBEKLER.find((o) => o.kural.test(k.konu.split(':')[0])) === OBEKLER[3] && OBEKLER.find((o) => o.kural.test(k.konu)) || OBEKLER.find((o) => o.kural.test(k.konu.split(':')[0]));
function yuvalar() {
  let kayit = {}; try { kayit = JSON.parse(localStorage.getItem('ocak-yer')) || {}; } catch { /* boş */ }
  const yeni = {}, gruplar = new Map(OBEKLER.map((o) => [o, []]));
  for (const n of dugumler.values()) if (n !== kok()) gruplar.get(n.obek ??= obekBul(n.k)).push(n);
  for (const [, l] of gruplar) {
    l.sort((a, b) => a.k.acilis - b.k.acilis || (a.k.kimlik < b.k.kimlik ? -1 : 1));
    const dolu = new Set();
    for (const n of l) { const y = kayit[n.k.kimlik]; n.yuva = Number.isInteger(y) && y < 40 && !dolu.has(y) ? y : -1; if (n.yuva >= 0) dolu.add(n.yuva); }
    for (const n of l) { if (n.yuva < 0) { let y = 0; while (dolu.has(y)) y++; n.yuva = y; dolu.add(y); } yeni[n.k.kimlik] = n.yuva; }
    l.sort((a, b) => a.yuva - b.yuva);
  }
  try { localStorage.setItem('ocak-yer', JSON.stringify(yeni)); } catch { /* gizli pencere */ }
  return gruplar;
}
function gerekli(n) { // adım yazısı gelip gidince harita oynamasın diye iki satırlık yer hep ayrılır
  return Math.max(n.ad.offsetHeight + 19 + 36, n.etiket.offsetHeight, 76);
}
function dalga(x, y, s) { return (gurultu(x * .021 + s, y * .021 + s * 1.7) - .5) * 2; }
function yumusat(p) { // noktalardan geçen yumuşak eğri
  let d = `M${p[0][0].toFixed(1)} ${p[0][1].toFixed(1)}`;
  for (let i = 0; i < p.length - 1; i++) {
    const a = p[i - 1] || p[i], b = p[i], c = p[i + 1], e = p[i + 2] || c;
    d += `C${[b[0] + (c[0] - a[0]) / 6, b[1] + (c[1] - a[1]) / 6, c[0] - (e[0] - b[0]) / 6, c[1] - (e[1] - b[1]) / 6, c[0], c[1]].map((v) => v.toFixed(1)).join(' ')}`;
  }
  return d;
}
function inceNokta(p) { // Catmull-Rom ile sık örnekleme (yaklaşık 6 px)
  const o = [];
  for (let i = 0; i < p.length - 1; i++) {
    const a = p[i - 1] || p[i], b = p[i], c = p[i + 1], e = p[i + 2] || c, m = Math.max(2, Math.round(Math.hypot(c[0] - b[0], c[1] - b[1]) / 6));
    for (let k = 0; k < m; k++) { const t = k / m, f = (q) => .5 * (2 * b[q] + (c[q] - a[q]) * t + (2 * a[q] - 5 * b[q] + 4 * c[q] - e[q]) * t * t + (3 * b[q] - a[q] - 3 * c[q] + e[q]) * t * t * t); o.push([f(0), f(1)]); }
  }
  o.push(p.at(-1)); return o;
}
function serit2(p, en) { // iki yanı ayrı çizilen şerit: en(t) yarı kalınlık
  const s = [], g = []; const n = p.length - 1;
  for (let i = 0; i <= n; i++) {
    const a = p[Math.max(0, i - 1)], b = p[Math.min(n, i + 1)], u = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1, w = Math.max(.2, en(i / n)), dx = -(b[1] - a[1]) / u * w, dy = (b[0] - a[0]) / u * w;
    s.push(`${(p[i][0] + dx).toFixed(1)} ${(p[i][1] + dy).toFixed(1)}`); g.push(`${(p[i][0] - dx).toFixed(1)} ${(p[i][1] - dy).toFixed(1)}`);
  }
  return `M${s.join('L')}L${g.reverse().join('L')}Z`;
}
function egri(a, b, c, e, m, gen) { // Bezier'i damar gibi hafif kıvırarak örnekler
  const p = [];
  for (let i = 0; i <= m; i++) {
    const t = i / m, u = 1 - t, x = u * u * u * a[0] + 3 * u * u * t * b[0] + 3 * u * t * t * c[0] + t * t * t * e[0], y = u * u * u * a[1] + 3 * u * u * t * b[1] + 3 * u * t * t * c[1] + t * t * t * e[1];
    const s = Math.sin(Math.PI * t) * gen; p.push([x + dalga(x, y, 3) * s, y + dalga(x, y, 8) * s]);
  }
  return p;
}

function yerlestir(zorla) {
  const W = harita.clientWidth, uy = harita.clientHeight, dar = W < 760, cift = W >= 1240, K = kok(), gruplar = yuvalar();
  const enler = dar ? W - 138 : cift ? Math.min(210, (W / 2 - 16 - 195 - 48 - 66 - 48) / 2) : W / 2 - 16 - (W < 900 ? 160 : 190) - 48;
  ocak.r = dar ? 62 : W < 900 ? 76 : cift ? 104 : 92;
  sahne.style.setProperty('--r', ocak.r + 'px');
  for (const n of dugumler.values()) if (n !== K) { n.etiket.style.width = enler + 'px'; n.e.classList.toggle('sol', !dar && n.obek.yon < 0); }
  const iz = JSON.stringify([W, uy, koyuMu.matches, !!biten.length, ...[...dugumler.values()].map((n) => [n.k.kimlik, n === K ? n.etiket.offsetHeight : gerekli(n)])]);
  if (iz === yerIzi && !zorla) return;
  const eskiY = yerIzi && olcu.W === W ? ocak.y : null; yerIzi = iz;
  let H, inis;
  const baslik = (o, x, y, sol) => {
    let b = obekler.get(o); if (!b) { b = el('div', 'obek', o.ad); obekler.set(o, b); dugumKutu.append(b); }
    b.hidden = !gruplar.get(o).length; b.classList.toggle('sol', sol); b.style.left = x + 'px'; b.style.top = y + 'px';
  };
  if (dar) {
    ocak.x = W / 2; ocak.y = ocak.r * 1.18 + 12;
    let y = ocak.y + ocak.r * 1.18 + (K ? K.etiket.offsetHeight : 0) + 18;
    for (const o of [OBEKLER[2], OBEKLER[1], OBEKLER[0], OBEKLER[3]]) {
      const l = gruplar.get(o); baslik(o, 126, y, false); if (!l.length) continue;
      y += 32;
      for (const n of l) { const h = Math.max(82, n.etiket.offsetHeight + 12); n.x = 78 + dalga(0, y, 5) * 6; n.y = y + h / 2; y += h; }
      y += 12;
    }
    H = Math.max(y + 8, uy);
    const govde = (t) => 17 + dalga(0, t * 1.5, 2) * 11;
    inis = egri([ocak.x - ocak.r * .95, ocak.y + 22], [ocak.x - ocak.r * 1.7, ocak.y + 40], [govde(0) + 2, ocak.y + 50], [govde(ocak.y + 130), ocak.y + 130], 8, 3);
    for (let t = ocak.y + 156; t < H - 12; t += 26) inis.push([govde(t), t]);
    inis.push([govde(H), H + 1]);
    for (const n of dugumler.values()) if (n !== K) {
      const p = egri([ocak.x - ocak.r * .95, ocak.y + 22], [ocak.x - ocak.r * 1.7, ocak.y + 40], [govde(0) + 2, ocak.y + 50], [govde(ocak.y + 130), ocak.y + 130], 8, 3), son = n.y - 44;
      for (let t = ocak.y + 156; t < son; t += 26) p.push([govde(t), t]);
      p.push([govde(son) + 2, son + 14], [(govde(son) + n.x - 37) / 2 - 2, n.y - 7], [n.x - 29, n.y]); n.nokta = p;
    }
  } else {
    const olc = (pay) => [-1, 1].map((yon) => {
      const l = OBEKLER.filter((o) => o.yon === yon).sort((a, b) => (a.ad === 'Düzen' || a.ad === 'Hikâye') - (b.ad === 'Düzen' || b.ad === 'Hikâye'));
      return l.map((o) => {
        const g = gruplar.get(o), sira = Math.max(1, ...g.map((n) => cift ? (n.yuva >> 1) + 1 : n.yuva + 1));
        const h = Array.from({ length: sira }, (_, i) => Math.max(76, ...g.filter((n) => (cift ? n.yuva >> 1 : n.yuva) === i).map(gerekli)) + pay);
        const ek = cift && g.some((n) => n.yuva === sira * 2 - 1) ? h[sira - 1] / 2 : 0;
        return { o, g, h, ek, boy: g.length ? 28 + h.reduce((a, b) => a + b, 0) + ek : 0, say: sira };
      });
    });
    const boyla = (y) => y.reduce((a, g) => a + g.boy, 0);
    let pay = 12, yanlar = olc(pay); if (Math.max(...yanlar.map(boyla)) + 12 > uy) yanlar = olc(pay = cift ? 14 : 3); // sığmıyorsa önce aralar daralır
    const boylar = yanlar.map(boyla);
    H = Math.max(uy, Math.max(...boylar) + 12, ocak.r * 2.4 + 150);
    ocak.x = W / 2; ocak.y = H / 2 - 26;
    const enCok = cift ? 195 : W < 900 ? 160 : 190;
    const kay = (y) => { const d = Math.abs(y - ocak.y); return enCok - 12 * sinirla((d - ocak.r * 1.5) / (H / 2 - ocak.r * 1.5 + 1), 0, 1); };
    yanlar.forEach((yan, i) => {
      const yon = i ? 1 : -1, satir = yan.reduce((a, g) => a + (g.boy ? g.say + 1 : 0), 0), bos = Math.min(58, (H - 16 - boylar[i]) / Math.max(1, satir));
      let y = (H - boylar[i] - bos * (satir - 1)) / 2;
      for (const { o, g, h, ek, boy } of yan) {
        baslik(o, ocak.x + yon * (kay(y) + 20), y, yon < 0); if (!boy) continue;
        const ust = y; y += 28 + bos * .3; const orta = [];
        h.forEach((b, s) => { orta.push(y + b / 2); y += b + bos; });
        y += ek;
        for (const n of g) {
          const s = cift ? n.yuva >> 1 : n.yuva, d = cift && n.yuva & 1;
          n.y = orta[s] + (d ? (h[s] + bos) / 2 : 0);
          n.x = ocak.x + yon * (kay(orta[s]) + (d ? 48 + enler + 66 : 0));
          const ga = sinirla(((ust + y) / 2 - ocak.y) / (H / 2), -1, 1) * .62, R = ocak.r * 1.13, S = [ocak.x + yon * Math.cos(ga) * R, ocak.y + Math.sin(ga) * R], C = [S[0] + yon * 40, S[1] + Math.sin(ga) * 24];
          if (!d) n.nokta = egri(S, C, [n.x - yon * 78, n.y + (S[1] - n.y) * .12], [n.x - yon * 29, n.y], 10, 5);
          else {
            const V = [ocak.x + yon * (kay(orta[s]) - 14), n.y];
            n.nokta = [...egri(S, C, [V[0] - yon * 40, n.y + (S[1] - n.y) * .1], V, 9, 5), ...egri(V, [V[0] + yon * 60, n.y], [n.x - yon * 90, n.y], [n.x - yon * 29, n.y], 9, sinirla((pay + bos) / 2 - 4, 2, 9)).slice(1)];
          }
        }
      }
    });
  }
  if (!dar) { // ocağın altından, Şef'in yazısının yanından alt alana iner
    const R = ocak.r * 1.13, gx = ocak.x - (W < 900 ? 100 : 106), S = [ocak.x - R * .68, ocak.y + R * .73], y1 = ocak.y + ocak.r * 1.75;
    inis = egri(S, [S[0] - 12, S[1] + 16], [gx - 3, y1 - 44], [gx, y1], 6, 2);
    for (let t = y1 + 26; t < H - 10; t += 26) inis.push([gx + dalga(9, t, 4) * 3, t]);
    inis.push([gx + dalga(9, H, 4) * 3, H + 1]);
  }
  olcu = { W, H, dar };
  ocak.inis = biten.length ? { ince: inceNokta(inis), k: { kimlik: 'inis' } } : null;
  if (!inisYol) { inisYol = svg('path', { class: 'inis' }); yollar.append(inisYol); }
  inisYol.setAttribute('d', ocak.inis ? serit2(ocak.inis.ince, (t) => 1.35 + 1.2 * Math.pow(1 - t, 3)) : '');
  if (eskiY !== null && Math.abs(eskiY - ocak.y) > 1 && !azMi.matches) sahne.animate([{ transform: `translateY(${eskiY - ocak.y}px)` }, { transform: 'none' }], { duration: 520, easing: 'cubic-bezier(.3, 0, .15, 1)' });
  if (K) { K.x = ocak.x; K.y = ocak.y; }
  sahne.style.height = H + 'px';
  yollar.setAttribute('width', W); yollar.setAttribute('height', H);
  const hr = ocak.r * 2.7; Object.assign(hale.style, { left: ocak.x - hr + 'px', top: ocak.y - hr + 'px', width: hr * 2 + 'px', height: hr * 2 + 'px' });
  for (const n of dugumler.values()) {
    n.e.style.left = n.x + 'px'; n.e.style.top = n.y + 'px';
    if (n === K || n.k.rol !== 'alt') { n.cizgi = ''; n.yol?.remove(); n.yol = null; continue; }
    n.cizgi = yumusat(n.nokta); n.ince = inceNokta(n.nokta);
    if (!n.yol) { n.yol = svg('g'); n.yol.append(svg('path', { class: 'kor' }), svg('path', { class: 'oz' })); yollar.append(n.yol); }
    n.yol.firstChild.setAttribute('d', serit2(n.ince, (t) => 1.35 + 1.5 * Math.pow(1 - t, 3))); n.yol.lastChild.setAttribute('d', n.cizgi);
  }
  zeminCiz();
}

// ---------- düğümler ----------
function dilim(i, n, r1, r2) {
  const bos = n > 1 ? .07 : 0, a = i / n * 6.2832 - 1.5708 + bos, b = (i + 1) / n * 6.2832 - 1.5708 - bos - (n === 1 ? .001 : 0), buyuk = b - a > 3.1416 ? 1 : 0;
  const q = (r, t) => `${(40 + Math.cos(t) * r).toFixed(2)} ${(40 + Math.sin(t) * r).toFixed(2)}`;
  return `M${q(r2, a)}A${r2} ${r2} 0 ${buyuk} 1 ${q(r2, b)}L${q(r1, b)}A${r1} ${r1} 0 ${buyuk} 0 ${q(r1, a)}Z`;
}
function carkCiz(n, g) { // süren adım hep tepededir; adım bitince çark bir diş döner
  const ad = g.adimlar, iz = g.durum + (g.durum === 'calisiyor' ? ad.map((a) => a[0]).join('') : '');
  if (n.carkIz === iz) return;
  const once = n.carkIz, eski = n.adimlar || [], ayni = once?.startsWith('calisiyor') && eski.length === ad.length, canli = g.durum === 'calisiyor';
  n.carkIz = iz; n.adimlar = ad;
  if (once?.startsWith('calisiyor') && !canli && !azMi.matches) { // iş bitti: halka bir an parlar, sonra söner
    const h = n.cark.cloneNode(true); n.govde.append(h);
    h.animate([{ opacity: 1, filter: 'brightness(1.9)' }, { opacity: .9, filter: 'brightness(1.2)', offset: .35 }, { opacity: 0, filter: 'brightness(.6)' }], { duration: 1100, easing: 'ease-out', fill: 'forwards' }).finished.then(() => h.remove());
  }
  const s = svg('svg', { viewBox: '0 0 80 80' }), ust = svg('svg', { viewBox: '0 0 80 80', class: 'yanar' });
  let don = 0;
  if (g.durum === 'soruyor' || g.durum === 'hata') s.append(svg('circle', { cx: 40, cy: 40, r: 36, class: 'uyari' }));
  else if (g.durum === 'bilinmiyor') s.append(svg('circle', { cx: 40, cy: 40, r: 35, class: 'belirsiz' }));
  else if (canli && ad.length) {
    ad.forEach((a, i) => {
      const yeni = ayni && eski[i] !== a ? ' yeni' : '', d = dilim(i, ad.length, 32, 38.5);
      if (a === 'suruyor') { s.append(svg('path', { d, class: 'altlik' + yeni })); ust.append(svg('path', { d, class: 'yanan' + yeni })); }
      else s.append(svg('path', { d, class: (a === 'bitti' ? 'bitti' : 'bekliyor') + yeni }));
    });
    const i = ad.indexOf('suruyor'); don = -((i < 0 ? 0 : i) + .5) / ad.length * 360;
  } else if (canli) ust.append(svg('circle', { cx: 40, cy: 40, r: 35.5, class: 'listesiz' }));
  n.cark.replaceChildren(s, ...(ust.childNodes.length ? [ust] : []));
  if (!ayni) { n.cark.style.transition = 'none'; n.cark.style.transform = `rotate(${don}deg)`; n.cark.offsetWidth; n.cark.style.transition = ''; }
  else n.cark.style.transform = `rotate(${don}deg)`;
  if (once !== undefined && !ayni && canli && !azMi.matches) n.cark.animate([{ opacity: 0, scale: .82 }, { opacity: 1, scale: 1 }], { duration: 700, easing: YAY });
}

// Demirin ısısı 0..1 arasında kayar. Birkaç kademe önceden çizilir, aradaki değerler ikisinin karışımıdır.
const KADEME = [0, .28, .46, .64, .82, 1];
function demirHazirla(n, eski) {
  n.aci = Math.round(Math.atan2(ocak.y - n.y, ocak.x - n.x) * 5) / 5; n.eski = Math.round(eski * 4) / 4;
  const iz = `${n.aci}/${n.eski}/${koyuMu.matches}`;
  if (n.dokuIzi !== iz) { n.dokuIzi = iz; n.doku = []; n.cizT = -1; }
}
const demirAl = (n, i) => n.doku[i] ??= demir(136, tohum(n.k.kimlik), n.aci, KADEME[i], n.eski);
function demirBas(c, n, T) { // verilen tuvale, verilen ısıda
  const i = KADEME.findLastIndex((k) => k <= T + 1e-6), g = c.getContext('2d'), k = i < KADEME.length - 1 ? (T - KADEME[i]) / (KADEME[i + 1] - KADEME[i]) : 0;
  g.globalCompositeOperation = 'copy'; g.globalAlpha = 1; g.drawImage(demirAl(n, i), 0, 0, c.width, c.height);
  if (k > .01) { g.globalCompositeOperation = 'source-atop'; g.globalAlpha = k; g.drawImage(demirAl(n, i + 1), 0, 0, c.width, c.height); }
}
function demirCiz(n) {
  n.cizT = n.T; demirBas(n.tc, n, n.T); n.e.style.setProperty('--t', n.T.toFixed(3));
}
const sogukluk = (dk) => Math.exp(-dk / 5); // biten iş dakikalar içinde kararır: 5 dk'da üçte bir, 15 dk'da soğuk

function dugumYap(k) {
  const e = el('button', 'dugum'), n = { e, k }; e.type = 'button';
  n.govde = el('span', 'govde'); n.tc = tuval(136); n.cark = el('span', 'cark'); n.damga = el('span', 'damga'); n.govde.append(n.tc, n.cark, n.damga);
  n.etiket = el('span', 'etiket'); n.ad = el('span', 'ad'); n.hal = el('span', 'hal'); n.is = el('span', 'is'); n.etiket.append(n.ad, n.hal, n.is);
  e.append(n.govde, n.etiket);
  e.addEventListener('pointerenter', (o) => { if (o.pointerType !== 'mouse' || sabit) return; clearTimeout(ustZaman); ustZaman = setTimeout(() => sec(k.kimlik), 90); });
  e.addEventListener('pointerleave', () => { clearTimeout(ustZaman); if (!sabit) ustZaman = setTimeout(() => { if (!sabit) sec(null); }, 160); });
  e.addEventListener('focus', () => { if (e.matches(':focus-visible') && !sabit) sec(k.kimlik); });
  e.addEventListener('blur', () => { if (!sabit && secili === k.kimlik) sec(null); });
  e.addEventListener('click', () => { clearTimeout(ustZaman); const ayni = sabit && secili === k.kimlik; sabit = !ayni; sec(ayni ? null : k.kimlik, true); });
  dugumKutu.append(e); return n;
}

function gorunum(k) {
  return { durum: k.durum, hal: [DURUM[k.durum], sure(k.beri)].filter(Boolean).join(', '),
    is: k.durum === 'bosta' ? '' : k.durum === 'calisiyor' ? k.adim || (k.adimlar.length && !k.planEski ? '' : k.gorevler[0]?.metin || k.not) || '' : k.ozet,
    adimlar: k.durum === 'calisiyor' && !k.planEski ? k.adimlar.map((a) => a.durum) : [], dk: k.beri ? (simdi() - k.beri) / 60000 : 1e6 };
}

function ciz() {
  const kalan = new Set();
  for (const k of veri.kartlar) {
    kalan.add(k.kimlik);
    let n = dugumler.get(k.kimlik); if (!n) dugumler.set(k.kimlik, n = dugumYap(k));
    n.k = k;
  }
  for (const [id, n] of dugumler) if (!kalan.has(id)) { n.e.remove(); n.yol?.remove(); dugumler.delete(id); if (secili === id) { sabit = false; sec(null); } }
  const K = kok(), g = new Map(); let calisan = 0;
  for (const n of dugumler.values()) {
    const v = gorunum(n.k); g.set(n, v); if (v.durum === 'calisiyor') calisan++;
    n.e.className = ['dugum', v.durum, n === K && 'ocak', n.e.classList.contains('sol') && 'sol', v.durum === 'bosta' && v.dk > 1440 && 'eski', n.k.kimlik === secili && 'odak'].filter(Boolean).join(' ');
    n.e.setAttribute('aria-pressed', String(sabit && n.k.kimlik === secili));
    yaz(n.ad, n.k.ad); yaz(n.hal, v.hal); yaz(n.is, v.is); yaz(n.damga, v.durum === 'soruyor' ? '?' : v.durum === 'hata' ? '!' : '');
  }
  yerlestir();
  for (const [n, v] of g) {
    if (n === K) continue;
    const etkin = v.durum === 'calisiyor' || v.durum === 'soruyor', bekle = bekleyen.has(n.k.kimlik); // işi yolda: kıvılcım çarpana dek tutuşmaz
    n.hedef = v.durum === 'calisiyor' ? 1 : v.durum === 'soruyor' ? .85 : v.durum === 'bosta' ? sogukluk(v.dk) : 0;
    n.T ??= azMi.matches || acildi ? (etkin ? 0 : n.hedef) : 0;
    demirHazirla(n, v.durum === 'bosta' ? sinirla(Math.log10(Math.max(1, v.dk / 60)) / 2, 0, 1) : 0);
    if (n.cizT < 0) demirCiz(n);
    if (!bekle) carkCiz(n, v);
    if (n.yol) {
      const son = Math.max(n.k.raporTs || 0, n.k.gorevler[0]?.ts || 0), sa = (simdi() - son) / 3600000;
      n.yol.classList.toggle('sicak', etkin && !bekle); n.yol.classList.toggle('odak', n.k.kimlik === secili);
      n.yol.firstChild.style.fillOpacity = etkin && !bekle ? '' : (.16 + .6 * Math.exp(-sa / 2.5)).toFixed(2);
    }
  }
  ocakAyarla(calisan);
  const say = (d) => veri.kartlar.filter((k) => k.durum === d).length;
  yaz($('sayim'), [['soruyor', 'cevabını bekliyor'], ['hata', 'hata verdi'], ['calisiyor', 'çalışıyor'], ['bilinmiyor', 'bilinmiyor'], ['bosta', 'boşta']]
    .filter(([d]) => say(d) || d === 'calisiyor').map(([d, a]) => `${say(d) || 'Kimse'} ${say(d) ? a : 'çalışmıyor'}`).join(', '));
  ayrintiCiz();
}

// ---------- ayrıntı levhası: düğümün yanından yaylanarak açılır, aynı yoldan kapanır ----------
function sec(kimlik, zorla) {
  if (secili === kimlik && !zorla) return;
  secili = kimlik; document.body.classList.toggle('secimli', !!kimlik);
  if (veri) ciz();
  for (const e of $('bitenler').querySelectorAll('.satir')) e.classList.toggle('odak', e.dataset.kimlik === kimlik);
}
const acikMi = () => ayrinti.classList.contains('acik');
function ayrintiYaz(k, ust, n) {
  const p = [];
  if (sabit) { const b = el('button', 'kapat', 'Kapat'); b.type = 'button'; b.onclick = () => { sabit = false; n.e.focus({ preventScroll: true }); sec(null, true); }; p.push(b); }
  p.push(el('h2', '', k.baslik), el('p', 'alt', ust));
  if (k.not) p.push(el('p', 'vurgu', k.not));
  if (k.durum === 'hata') p.push(el('p', 'vurgu', k.ozet));
  if (k.soru) p.push(el('h3', '', 'Sana sorduğu'), el('p', 'buyuk', k.soru));
  if (k.durum === 'calisiyor') p.push(el('h3', '', 'Şu an'), el('p', 'buyuk', k.adim || 'Adımını yazmamış, bilinmiyor.'));
  const liste = (l, sinif, f) => { const u = el('ul', sinif); for (const x of l) { const [c, a, b] = f(x), li = el('li', c); li.append(el('span', '', a), el('span', '', b)); u.append(li); } return u; };
  const is = () => k.gorevler.length && p.push(el('h3', '', k.gorevler.length > 1 ? 'Şef\'in verdiği son işler' : 'Şef\'in verdiği iş'), liste(k.gorevler, 'tarihli', (g) => ['', saat(g.ts), g.metin]));
  const adim = () => p.push(el('h3', '', k.planEski ? 'Önceki işin adımları (şimdiki için yazmamış)' : k.durum === 'calisiyor' || k.durum === 'soruyor' ? 'Adımlar' : 'Son işin adımları'),
    k.adimlar.length ? liste(k.adimlar, '', (a) => [a.durum, ADIM[a.durum], a.ad]) : el('p', 'soluk', 'Adım yazmamış.'));
  const rapor = () => p.push(el('h3', '', k.rapor && k.raporTs ? `Son raporu, ${saat(k.raporTs)}` : 'Son raporu'), el('p', k.rapor ? '' : 'soluk', k.rapor || 'Henüz rapor yok.'));
  for (const f of k.durum === 'calisiyor' || k.durum === 'soruyor' ? [adim, is, rapor] : [rapor, is, adim]) f();
  return p;
}
function ayrintiCiz() {
  const n = dugumler.get(secili), k = n?.k;
  if (!k) { ayrinti.classList.remove('acik'); ayrintiIzi = ''; return; }
  const ust = [DURUM[k.durum], sure(k.beri)].filter(Boolean).join(', ') + (k.durum === 'calisiyor' && k.sonHareket ? `. Son hareket: ${sure(k.sonHareket).replace(/(dk|sa|gün)$/, '$1 önce')}` : '');
  const iz = JSON.stringify([k, ust, sabit]), acikti = acikMi(), yeni = ayrinti.dataset.kimlik !== k.kimlik || !acikti;
  const taraf = olcu.dar ? 'dar' : n === kok() || n.x < ocak.x ? 'sag' : 'sol', eskiR = acikti && yeni ? ayrinti.getBoundingClientRect() : null, tasin = eskiR && ayrinti.dataset.taraf === taraf;
  if (eskiR && !tasin) { // öbür yana geçiyor: eskisi yerinde kapanır, yenisi orada açılır
    const h = ayrinti.cloneNode(true); h.removeAttribute('id'); h.setAttribute('aria-hidden', 'true'); document.body.append(h); h.offsetWidth; h.classList.remove('acik'); setTimeout(() => h.remove(), 450);
  }
  if (yeni && !tasin) { ayrinti.style.transition = 'none'; ayrinti.classList.remove('acik'); }
  if (iz !== ayrintiIzi) {
    const yer = ayrinti.scrollTop; ayrintiIzi = iz; ayrinti.dataset.kimlik = k.kimlik;
    ayrinti.replaceChildren(...ayrintiYaz(k, ust, n)); ayrinti.scrollTop = yeni ? 0 : yer;
  }
  ayrinti.classList.toggle('sabit', sabit); ayrinti.dataset.taraf = taraf;
  // Levha düğümün ve yolunun üstünü örtmez: geniş ekranda ocağın öbür yanında, darda düğümün uzağındaki yarıda durur.
  const kutu = harita.getBoundingClientRect(), st = ayrinti.style;
  if (taraf === 'dar') {
    const y = n.y - harita.scrollTop, asagi = y < kutu.height / 2, son = innerHeight;
    st.left = '12px'; st.right = 'auto'; st.width = ''; st.maxHeight = (asagi ? son - kutu.top - y - 66 : kutu.top + y - 66) + 'px'; // aşağıda alt alanın üstüne de uzanır
    st.top = asagi ? 'auto' : '10px'; st.bottom = asagi ? '10px' : 'auto'; st.setProperty('--gx', '0px'); st.setProperty('--gy', asagi ? '-16px' : '16px');
  } else {
    const sag = taraf === 'sag';
    st.left = sag ? 'auto' : '16px'; st.right = sag ? '24px' : 'auto'; st.width = Math.min(400, kutu.width / 2 - ocak.r - 40) + 'px';
    st.maxHeight = innerHeight - kutu.top - 24 + 'px'; st.bottom = 'auto'; st.setProperty('--gx', sag ? '-22px' : '22px'); st.setProperty('--gy', '0px');
    st.top = kutu.top + sinirla(n.y - harita.scrollTop - ayrinti.offsetHeight / 2, 12, Math.max(12, innerHeight - kutu.top - ayrinti.offsetHeight - 12)) + 'px';
  }
  if (!yeni) return;
  if (tasin) {
    if (azMi.matches) return;
    const r = ayrinti.getBoundingClientRect();
    ayrinti.animate([{ translate: `0 ${eskiR.top - r.top}px`, height: eskiR.height + 'px' }, { translate: '0 0', height: r.height + 'px' }], { duration: 420, easing: 'cubic-bezier(.25, .1, .1, 1)' });
    for (const c of ayrinti.children) c.animate([{ opacity: .2 }, { opacity: 1 }], { duration: 240 });
  } else { ayrinti.offsetWidth; ayrinti.style.transition = ''; ayrinti.classList.add('acik'); }
}

// ---------- alt alan: "senden ne bekleniyor" ve "bugün ne bitti" ----------
const satirlar = new Map(); // kimlik + saat -> satır
let altIzi = '', altNokta = [], levhaIzi = '', altKip = '', altBoy = 0;
const satirAd = (b) => b.kimlik + b.ts;
function satirYap(b) {
  const e = el('li'), d = el('button', 'satir'), s = { e, d, b }; d.type = 'button'; d.dataset.kimlik = b.kimlik;
  s.c = tuval(52); s.c.className = 'boncuk'; s.yazi = el('span', 'yazi'); s.kim = el('b'); s.metin = el('span', 'metin');
  const t = el('time', '', kisaSaat(b.ts)); t.dateTime = new Date(b.ts).toISOString();
  s.yazi.append(s.kim, ' ', t, ' ', s.metin); d.append(s.c, s.yazi); e.append(d);
  d.addEventListener('click', () => {
    const n = dugumler.get(b.kimlik); if (!n) return;
    clearTimeout(ustZaman); sabit = true; sec(b.kimlik, true);
    const y = n.y - harita.scrollTop; if (y < 60 || y > harita.clientHeight - 60) harita.scrollTo({ top: n.y - harita.clientHeight / (olcu.dar ? 4 : 2), behavior: azMi.matches ? 'auto' : 'smooth' });
  });
  return s;
}
// Metin işin adıdır; başlıksız işte raporun ilk cümlesi gelir. İki satıra sığmazsa ortadan kesilmez: ana cümlesi (":" ya da ";" öncesi) yazılır.
function sigdir(s) {
  const m = s.b.metin, kes = (d) => { const i = m.search(d); return i > 8 ? m.slice(0, i) + '.' : null; };
  const kutu = olcu.dar ? s.metin : s.yazi, sigar = () => kutu.offsetHeight <= parseFloat(getComputedStyle(kutu).lineHeight) * 2 + 2;
  for (const a of [/…$/.test(m) ? null : m, kes(/;\s/), kes(/:\s/)]) if (a) { yaz(s.metin, a); if (sigar()) return; }
  yaz(s.metin, 'İş bitti');
}
// Veriyi yerleştirir; harita yüksekliğini bu belirler. "isikli": ışığı yolda olan satırlar, ışık varınca görünür.
function altVeri(isikli) {
  const bk = $('beklenen'), bi = $('bitenler'), b = veri.beklenen, dar = innerWidth < 760;
  biten = (gun?.bitenler || []).filter((x) => veri.kartlar.some((k) => k.kimlik === x.kimlik)).slice(0, dar || innerHeight < 800 ? 3 : 4);
  if (b) {
    clearTimeout(bk.zaman); yaz(bk.lastElementChild, b.metin); bk.classList.remove('sonen');
    if (bk.hidden) { bk.hidden = false; if (!azMi.matches && acildi) bk.animate([{ opacity: 0, filter: 'brightness(.35)' }, { opacity: 1, filter: 'brightness(.5)', offset: .35 }, { opacity: 1, filter: 'none' }], { duration: 1600, easing: 'ease-out' }); }
  } else if (!bk.hidden && !bk.classList.contains('sonen')) { // cevap verildi: levha soğur, sonra yer haritaya kalır
    bk.classList.add('sonen'); bk.zaman = setTimeout(() => { bk.hidden = true; bk.classList.remove('sonen'); altVeri(); ciz(); altYerlestir(); }, azMi.matches ? 0 : 900);
  }
  const liste = bi.querySelector('ol'), once = new Map([...satirlar.values()].map((s) => [s, s.e.offsetTop])), kalan = new Set(biten.map(satirAd));
  for (const [a, s] of satirlar) if (!kalan.has(a)) { s.e.remove(); satirlar.delete(a); }
  biten.forEach((x, i) => {
    let s = satirlar.get(satirAd(x));
    if (!s) {
      satirlar.set(satirAd(x), s = satirYap(x)); s.yeni = !!acildi;
      if (isikli?.has(satirAd(x))) { s.d.classList.add('bekler'); s.zaman = setTimeout(() => satirYak(s), 15000); }
    }
    s.b = x; if (liste.children[i] !== s.e) liste.insertBefore(s.e, liste.children[i] || null);
  });
  bi.hidden = !biten.length; alt.classList.toggle('sorulu', !bk.hidden); alt.hidden = bk.hidden && bi.hidden;
  const kip = [innerWidth, innerHeight, bk.hidden, biten.length].join(); if (kip !== altKip) { altKip = kip; altBoy = 0; } alt.style.minHeight = '';
  s0: for (const s of satirlar.values()) { s.n = null; for (const k of veri.kartlar) if (k.kimlik === s.b.kimlik) { s.n = { k }; yaz(s.kim, k.ad); continue s0; } }
  for (const s of satirlar.values()) if (s.sigIzi !== s.b.metin + innerWidth + s.kim.textContent + alt.className) { s.sigIzi = s.b.metin + innerWidth + s.kim.textContent + alt.className; olcu.dar = dar; sigdir(s); }
  // Satırlar kısalınca alan küçülür ve yeri haritaya kalır; ışık yoldayken harita oynamasın diye küçülme hareketin bitmesini bekler.
  const suruyor = isikli?.size || kareler.size || $('bitenler').querySelector('.bekler');
  altBoy = suruyor ? Math.max(altBoy, alt.offsetHeight) : alt.offsetHeight; alt.style.minHeight = altBoy + 'px';
  if (!azMi.matches && acildi) for (const s of satirlar.values()) {
    const y = once.get(s);
    if (y !== undefined && y !== s.e.offsetTop) s.e.animate([{ transform: `translateY(${y - s.e.offsetTop}px)` }, { transform: 'none' }], { duration: 560, easing: 'cubic-bezier(.3, 0, .15, 1)' });
    else if (s.yeni && !s.d.classList.contains('bekler')) s.e.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 600 });
    s.yeni = false;
  }
}
// Zeminin, damarın ve boncukların çizimi: haritanın kaldığı yerden sürer.
function altYerlestir() {
  if (alt.hidden) return;
  const W = alt.clientWidth, H = alt.clientHeight, uy = harita.clientHeight, A = alt.getBoundingClientRect();
  for (const s of satirlar.values()) {
    const n = dugumler.get(s.b.kimlik), T = Math.round(sogukluk((simdi() - s.b.ts) / 60000) * 20) / 20, iz = T + n.dokuIzi;
    if (s.cizIzi !== iz) { s.cizIzi = iz; demirBas(s.c, n, T); }
  }
  const yer = [...$('bitenler').querySelectorAll('.boncuk')].map((c) => { const r = c.getBoundingClientRect(); return [r.left - A.left + r.width / 2, c.closest('li').offsetTop + $('bitenler').offsetTop + c.offsetTop + c.offsetHeight / 2]; });
  const iz = JSON.stringify([W, H, uy, yer.map((p) => p.map(Math.round)), koyuMu.matches, ocak.x, ocak.y]);
  if (iz !== altIzi) {
    altIzi = iz; const [c, x2] = levhaDoku(W, H, uy), koyu = koyuMu.matches; let ince = null;
    if (yer.length && ocak.inis) {
      const gx = ocak.inis.ince.at(-1)[0], [bx, by] = yer[0], p = Math.abs(gx - bx) < 6 ? [[gx, -2], [bx, by - 12]] : egri([gx, -2], [gx, by * .55], [bx, by * .35], [bx, by - 12], 8, 2);
      altNokta = inceNokta([...p, [bx, by]]);
      yer.slice(1).forEach(([x, y], i) => p.push([x + dalga(x, y, i) * 2, (y + yer[i][1]) / 2], [x, y]));
      ince = inceNokta(p); olukCiz(x2, [{ ince, dip: 0, k: { kimlik: 'biten' } }]);
    } else altNokta = [];
    const g = x2.createLinearGradient(0, 0, 0, 9); g.addColorStop(0, koyu ? '#000000a0' : '#4b575c55'); g.addColorStop(1, '#00000000'); x2.fillStyle = g; x2.fillRect(0, 0, W, 9); // dövme basamak
    const z = $('altzemin'); z.width = c.width; z.height = c.height; z.getContext('2d').drawImage(c, 0, 0);
    const y = $('altyol'); y.setAttribute('width', W); y.setAttribute('height', H); y.replaceChildren(svg('path', { class: 'inis', d: ince ? serit2(ince, () => 1.35) : '' }));
  }
  const son = biten[0] ? .2 + .6 * Math.exp(-(simdi() - biten[0].ts) / 3600000 / 2.5) : 0; // son biten işten bu yana soğuyan damar
  for (const p of document.querySelectorAll('.inis')) p.style.fillOpacity = son.toFixed(2);
  const bk = $('beklenen'); if (!bk.hidden) { const w = bk.clientWidth, h = bk.clientHeight, li = `${w}/${h}`; if (li !== levhaIzi) { levhaIzi = li; bk.querySelector('canvas')?.remove(); bk.prepend(kizginLevha(w, h)); } }
}
// Ocaktan yeni çıkmış, daha dövülmemiş kızgın levha: cevap bekleyen soru bunun üstünde durur.
function kizginLevha(w, h) {
  const o = 1.5, n = Math.round(w * o), m = Math.round(h * o), c = tuval(n, m), x2 = c.getContext('2d'), im = x2.createImageData(n, m), d = im.data, y0 = new Float32Array(n * m), kn = new Float32Array(n * m);
  for (let y = 0; y < m; y++) for (let x = 0; x < n; x++) {
    const X = x / o, Y = y / o, R = 13, qx = Math.max(R - X, X - w + R, 0), qy = Math.max(R - Y, Y - h + R, 0), pay = qx && qy ? R - Math.hypot(qx, qy) : Math.min(X, Y, w - X, h - Y);
    const k = pay - 3.5 - (gurultu(X * .05 + 3, Y * .05 + 8) - .5) * 6 - (gurultu(X * .16, Y * .16) - .5) * 2, i = y * n + x, q = hucre(X / 27 + 2, Y / 27 + 6);
    kn[i] = k; y0[i] = Math.min(1, Math.sqrt(Math.max(0, k) / 12)) * 7 + q[0] * q[0] * 5 + bulut(X * .07, Y * .07) * 2;
  }
  for (let y = 0; y < m; y++) for (let x = 0; x < n; x++) {
    const i = y * n + x, k = kn[i]; if (k < -.7) continue;
    const gx = (y0[y * n + Math.min(n - 1, x + 1)] - y0[y * n + Math.max(0, x - 1)]) * o * .5, gy = (y0[Math.min(m - 1, y + 1) * n + x] - y0[Math.max(0, y - 1) * n + x]) * o * .5, b = 1 / Math.sqrt(gx * gx + gy * gy + 1);
    const X = x / o, Y = y / o, is = Math.max(0, (-gx * .35 - gy * .8 + .7) * b), ku = Math.exp(-Math.max(0, k) / 7), pul = bulut(X * .045 + 40, Y * .045 + 3);
    const e = sicaklik(.33 + .3 * ku + (pul - .5) * .22 - (pul > .62 ? .05 : 0)), j = i * 4; // kenarı ocağın ağzında kalmış gibi daha sıcak
    d[j] = e[0] * (.62 + is * .5) + 16 * is; d[j + 1] = e[1] * (.62 + is * .5) + 14 * is; d[j + 2] = e[2] * (.62 + is * .5) + 14 * is; d[j + 3] = sinirla(k + .7, 0, 1) * 255;
  }
  x2.putImageData(im, 0, 0); return c;
}

// ---------- yenileme ----------
let zamanlayici = 0, tur = 0;
const al = async (yol) => { const c = await fetch(yol, { cache: 'no-store', signal: AbortSignal.timeout(20000) }); if (!c.ok) throw new Error(String(c.status)); return c.json(); };
async function yenile() {
  clearTimeout(zamanlayici);
  if (document.hidden) return;
  try {
    const yeni = await al('durum.json'), eski = veri, once = new Map(eski?.kartlar.map((k) => [k.kimlik, k.durum]));
    if (!gun || tur++ % 6 === 0 || yeni.kartlar.some((k) => once.get(k.kimlik) !== k.durum)) gun = await al('gun.json').catch(() => gun);
    veri = yeni; sonBasari = Date.now(); fark = veri.simdi - sonBasari;
    document.body.classList.remove('kopuk'); yaz($('baglanti'), veri.uyarilar.join(' '));
    // Sekme gizliyken biriken olaylar toplu patlamasın: yalnız yeni geçen kısa sürede olanlar oynatılır.
    const olay = eski && yeni.simdi - eski.simdi < 20000 ? olaylariBul(eski, yeni) : [];
    altVeri(new Set(olay.filter((o) => o.satir).map((o) => o.satir))); ciz(); altYerlestir();
    if (!acildi) acilis(); else olay.forEach(sirala);
  } catch (h) {
    document.body.classList.add('kopuk');
    yaz($('baglanti'), sonBasari ? `Pano bağlantısı koptu. Gördüklerin ${kisaSaat(sonBasari + fark)} saatindeki bilgiler, şimdi değişmiş olabilir.` : 'Pano sunucusuna ulaşılamıyor. Panoyu yeniden aç.');
    console.error(h);
  }
  zamanlayici = setTimeout(yenile, 2000);
}
function hepsiniCiz() { if (veri) { altVeri(); ciz(); altYerlestir(); } }
document.addEventListener('visibilitychange', () => { document.body.classList.toggle('dur', document.hidden); if (!document.hidden) { canlan(); yenile(); } });
document.addEventListener('keydown', (o) => { if (o.key === 'Escape' && secili) { sabit = false; sec(null, true); } });
harita.addEventListener('click', (o) => { if (sabit && !o.target.closest('.dugum')) { sabit = false; sec(null, true); } });
harita.addEventListener('scroll', () => { if (secili) ayrintiCiz(); }, { passive: true });
let boyutZaman = 0; new ResizeObserver(() => { clearTimeout(boyutZaman); boyutZaman = setTimeout(hepsiniCiz, 120); }).observe(harita);
koyuMu.addEventListener('change', hepsiniCiz);
