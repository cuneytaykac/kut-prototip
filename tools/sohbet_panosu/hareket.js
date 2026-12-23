'use strict';
// Hareketler. Her biri gerçek bir şeyi anlatır:
//   ocağın harı = kaç sohbet çalışıyor · çekiç ve kıvılcım = Şef iş verdi · geri dönen ışık = rapor geldi
//   demirin rengi = çalışıyor ya da ne kadar önce bitti · dönen halka = adım bitti
// Olay yokken çizim seyrektir (boşta saniyede 2, çalışırken 15 kare); olay sürerken ekran hızında çizilir.

// ---------- ocak ----------
const F = { g: 0, hedef: .1, ek: 0, faz: 0, yut: -1e9, isin: 0, hale: -1, n: 0, calisan: 0 };
function ocakAyarla(calisan) {
  F.calisan = calisan; F.hedef = calisan ? .34 + .66 * (1 - Math.exp(-calisan / 3)) : .08; // 1 sohbet .53, 3 sohbet .76, 6 sohbet .91
  const K = kok(), n = Math.round(ocak.r * 2.36 * 1.5); if (!K || F.n === n) return;
  F.n = n; [F.soguk, F.yarik] = ocakCiz(n, .46, true); [F.sicak] = ocakCiz(n, 1.1);
  F.c = K.tc; F.c.width = F.c.height = n; F.x = F.c.getContext('2d'); F.isik = tuval(n >> 1); F.ix = F.isik.getContext('2d');
  F.bulut ??= (() => { // akan ışığın kendisi: yumuşak lekeler
    const N = 160, c = tuval(N), x = c.getContext('2d'), im = x.createImageData(N, N);
    for (let j = 0; j < N; j++) for (let i = 0; i < N; i++) { const a = sinirla((bulut(i / 13 + 4, j / 13 + 17) - .46) * 4.2, 0, 1); im.data.set([255, 150 + 80 * a, 60 + 110 * a, a * 255], (j * N + i) * 4); }
    x.putImageData(im, 0, 0); return c;
  })();
  ocakKare(performance.now());
}
function ocakKare(t) {
  const { x, ix, n } = F, h = n >> 1, g = sinirla(F.g + F.ek, 0, 1.25), nefes = azMi.matches ? .5 : .5 - .5 * Math.cos(t / (F.calisan ? 4000 : 6500) * 6.2832);
  x.globalCompositeOperation = 'copy'; x.globalAlpha = 1; x.drawImage(F.soguk, 0, 0);
  x.globalCompositeOperation = 'source-atop'; x.globalAlpha = sinirla(g * (.86 + .14 * nefes) + (F.calisan ? 0 : .09 * nefes), 0, 1); x.drawImage(F.sicak, 0, 0);
  // Işık ortadan dışa, çalışanlara doğru akar: iki büyüyen katman sırayla belirip söner.
  ix.globalCompositeOperation = 'source-over'; ix.clearRect(0, 0, h, h);
  for (const f of [F.faz % 1, (F.faz + .5) % 1]) { const b = h * (1.05 + f * .95); ix.globalAlpha = Math.sin(Math.PI * f) ** .8; ix.drawImage(F.bulut, h / 2 - b / 2, h / 2 - b / 2, b, b); }
  ix.globalCompositeOperation = 'destination-in'; ix.globalAlpha = 1; ix.drawImage(F.yarik, 0, 0, h, h);
  x.globalCompositeOperation = 'lighter'; x.globalAlpha = sinirla(.05 + .12 * nefes + g * .85, 0, 1); x.drawImage(F.isik, 0, 0, n, n);
  const y = (t - F.yut) / 1000; // yutulan rapor: kıyıdan ortaya kapanan halka
  const on = t < F.isin; // ön hazırlık: halka görünmeyecek kadar soluk çizilir
  if (y < 1 || on) {
    const r = n / 2.36 * .82 * (on ? .5 : (1 - y) ** 1.6), kal = n * .075, m = n / 2, q = x.createRadialGradient(m, m, Math.max(0, r - kal), m, m, r + kal);
    q.addColorStop(0, '#fff0'); q.addColorStop(.5, y < .5 ? '#fff4dc' : '#ffd08a'); q.addColorStop(1, '#fff0');
    x.save(); x.beginPath(); x.arc(m, m, n / 2.36 * .83, 0, 6.2832); x.clip(); x.globalAlpha = on ? .004 : .75 * (1 - y); x.fillStyle = q; x.fillRect(0, 0, n, n); x.restore();
  }
  x.globalAlpha = 1;
  const ha = sinirla(.3 + g * .7, 0, 1); if (Math.abs(ha - F.hale) > .008) hale.style.opacity = F.hale = ha;
}

// ---------- ısı: ocak ve demirler hedefe kayar ----------
let sonKare = 0, tikZaman = 0;
function kare(t) {
  const dt = Math.min(.3, (t - sonKare) / 1000); sonKare = t; let isinan = false;
  if (Math.abs(F.hedef - F.g) > .004) { F.g += (F.hedef - F.g) * (1 - Math.exp(-dt / (acildi === 2 ? 1.3 : .3))); isinan = true; } else F.g = F.hedef;
  if (F.ek > .004) { F.ek *= Math.exp(-dt / .55); isinan = true; } else F.ek = 0;
  F.faz += dt * (F.calisan || F.ek ? .1 + F.g * .16 : 0);
  if (F.n && !(azMi.matches && !isinan && F.durgun)) ocakKare(t);
  F.durgun = !isinan;
  for (const n of dugumler.values()) {
    if (n.T === undefined || n.dokuIzi === undefined || n.tut || bekleyen.has(n.k.kimlik)) continue;
    const f = n.hedef - n.T; if (Math.abs(f) < .003) { if (n.T !== n.cizT && Math.abs(n.T - n.cizT) > .002) demirCiz(n); continue; }
    n.T += sinirla(f, -dt * (acildi === 2 ? .14 : 2.5), dt * (acildi === 2 ? .42 : 2.5)); isinan = true; // tutuşması iki buçuk saniye
    if (Math.abs(n.T - n.cizT) > .008 || n.T === n.hedef) demirCiz(n);
  }
  return isinan;
}
function tik() {
  clearTimeout(tikZaman); if (document.hidden) return;
  const isinan = kareler.size ? true : kare(performance.now());
  tikZaman = setTimeout(tik, isinan || F.calisan && !azMi.matches ? 66 : 500);
}
function canlan() { sonKare = performance.now(); if (kareler.size) kareIstek ||= requestAnimationFrame(dongu); tik(); }

// ---------- kare döngüsü: yalnız olay sürerken ----------
const kareler = new Set(); let kareIstek = 0;
function dongu(t) {
  kareIstek = 0; kare(t);
  for (const f of kareler) if (f(t) === false) kareler.delete(f);
  if (kareler.size && !document.hidden) kareIstek = requestAnimationFrame(dongu);
}
function kareEkle(f) { kareler.add(f); kareIstek ||= requestAnimationFrame(dongu); }
function parcaTuvali(kutu, x, y, w, h) {
  const c = tuval(Math.ceil(w), Math.ceil(h)); c.style.left = x + 'px'; c.style.top = y + 'px'; kutu.append(c);
  const g = c.getContext('2d'); g.translate(-x, -y); g.lineCap = 'round'; return [c, g];
}
const RENK = Array.from({ length: 33 }, (_, i) => { const e = sicaklik(.34 + .66 * i / 32); return `rgb(${e.map(Math.round).join()})`; });
const leke = (g, x, y, r, renk, a) => { const q = g.createRadialGradient(x, y, 0, x, y, r); q.addColorStop(0, renk + 'ff'); q.addColorStop(.4, renk + '66'); q.addColorStop(1, renk + '00'); g.globalAlpha = a; g.fillStyle = q; g.fillRect(x - r, y - r, r * 2, r * 2); };

function sicra(kutu, x, y, adet, guc, yon = null) { // demire çarpan darbenin kıvılcımı; yon verilirse o yana saçılır
  const s = 95 * guc, [c, g] = parcaTuvali(kutu, x - s, y - s, s * 2, s * 2), t0 = performance.now();
  const p = Array.from({ length: adet }, () => { const a = yon === null ? Math.random() * 6.283 : yon + (Math.random() - .5) * 2.1, v = (60 + Math.random() ** 2 * 190) * guc; return { vx: Math.cos(a) * v, vy: Math.sin(a) * v - 40 * guc, o: .28 + Math.random() * .42, r: .8 + Math.random() * 1.2 }; });
  kareEkle((t) => {
    const z = (t - t0) / 1000; g.clearRect(x - s, y - s, s * 2, s * 2);
    if (z > .72) { c.remove(); return false; }
    if (z < .22) leke(g, x, y, 46 * guc, '#ffc27a', (1 - z / .22) * .9);
    for (const q of p) {
      const k = 1 - z / q.o; if (k <= 0) continue;
      const u = (1 - Math.exp(-3 * z)) / 3, X = x + q.vx * u * 1.5, Y = y + q.vy * u * 1.5 + 210 * z * z, hx = q.vx * Math.exp(-3 * z) * .035, hy = (q.vy * Math.exp(-3 * z) + 420 * z) * .035;
      g.strokeStyle = RENK[Math.round(12 + 20 * k)]; g.globalAlpha = Math.min(1, k * 1.8); g.lineWidth = q.r * (.6 + k);
      g.beginPath(); g.moveTo(X, Y); g.lineTo(X - hx, Y - hy); g.stroke();
    }
  });
}

// Damar boyunca ilerleyen ısı. Öndeki nokta hızlanır; geçtiği her yer o an ısınır, sonra kendi başına soğur.
function akis(kutu, nokta, { sure: T, us = 1.8, rapor = false, koz = 0, varis, son }) {
  const N = nokta.length - 1, u = [0]; for (let i = 1; i <= N; i++) u[i] = u[i - 1] + Math.hypot(nokta[i][0] - nokta[i - 1][0], nokta[i][1] - nokta[i - 1][1]);
  const L = u[N] || 1, vakit = u.map((x) => (x / L) ** (1 / us) * T), soguma = rapor ? 300 : 430, koyu = koyuMu.matches;
  const xs = nokta.map((q) => q[0]), ys = nokta.map((q) => q[1]), b = 44, x0 = Math.min(...xs) - b, y0 = Math.min(...ys) - b, w = Math.max(...xs) - x0 + b, h = Math.max(...ys) - y0 + b;
  const [c, g] = parcaTuvali(kutu, x0, y0, w, h), t0 = performance.now(); let vardi = false;
  const yer = (z) => { const x = z ** us * L; let i = 1; while (i < N && u[i] < x) i++; const k = sinirla((x - u[i - 1]) / (u[i] - u[i - 1] || 1), 0, 1), a = nokta[i - 1], e = nokta[i]; return [a[0] + (e[0] - a[0]) * k, a[1] + (e[1] - a[1]) * k]; };
  const suru = Array.from({ length: koz }, () => { const z = .05 + Math.random() * .93; return { t: z * T, p: yer(z), vx: (Math.random() - .5) * 90, vy: -20 - Math.random() * 70, o: .25 + Math.random() * .4, r: .7 + Math.random() * 1.1 }; });
  kareEkle((t) => {
    const g0 = t - t0, z = Math.min(1, Math.max(0, g0) / T); g.clearRect(x0, y0, w, h);
    if (g0 >= T && !vardi) { vardi = true; varis?.(); }
    if (g0 > T + soguma * 3.2) { c.remove(); son?.(); return false; }
    for (const kat of [0, 1]) {
      g.globalCompositeOperation = kat || !koyu ? 'source-over' : 'lighter';
      for (let i = 0; i < N; i++) {
        const yas = g0 - vakit[i]; if (yas < 0) break; const isi = Math.exp(-yas / soguma); if (isi < .04) continue;
        g.strokeStyle = rapor && isi > .5 ? (koyu ? '#f3f6f5' : kat ? '#ffffff' : '#5e7a88') : RENK[Math.round(isi * 32)]; g.globalAlpha = kat ? Math.min(1, isi * 2.2) : isi * .2; g.lineWidth = kat ? 1.6 + 2.6 * isi : 5 + 10 * isi;
        g.beginPath(); g.moveTo(nokta[i][0], nokta[i][1]); g.lineTo(nokta[i + 1][0], nokta[i + 1][1]); g.stroke();
      }
    }
    const sol = z < 1 ? Math.min(1, g0 / 90) : Math.max(0, 1 - (g0 - T) / 160);
    if (sol > 0) { const [x, y] = yer(z); leke(g, x, y, 26 + 10 * z, rapor ? (koyu ? '#cfe0e6' : '#5e7a88') : '#ff8a3c', sol * .8); leke(g, x, y, 8 + 2 * z, rapor ? '#ffffff' : '#fff0cc', sol); }
    for (const q of suru) {
      const s = (g0 - q.t) / 1000; if (s < 0 || s > q.o) continue; const k = 1 - s / q.o, X = q.p[0] + q.vx * s, Y = q.p[1] + q.vy * s + 170 * s * s;
      g.globalAlpha = Math.min(1, k * 1.5); g.strokeStyle = RENK[Math.round(10 + 20 * k)]; g.lineWidth = q.r * (.6 + k); g.beginPath(); g.moveTo(X, Y); g.lineTo(X - q.vx * .03, Y - (q.vy + 340 * s) * .03); g.stroke();
    }
    g.globalAlpha = 1;
  });
}

// Şef'in çekici: damarın ocaktan çıktığı yere bir kez vurur.
function cekic(S, yon, vur, kutu = kivilcim) {
  const kol = 86, dur = yon < 0 ? 2.05 : 1.09; // vuruş anında sapın açısı (sapın ucundan başa)
  const P = [S[0] - Math.cos(dur) * kol + yon * Math.sin(dur) * 20, S[1] - Math.sin(dur) * kol - yon * Math.cos(dur) * 20];
  const n = 260, [c, g] = parcaTuvali(kutu, S[0] - n / 2, S[1] - n / 2 - 40, n, n), t0 = performance.now(); let vurdu = false;
  const demirRenk = g.createLinearGradient(0, -24, 0, 24); [[0, '#8d9aa1'], [.18, '#5b686f'], [.55, '#38434a'], [1, '#20282d']].forEach(([a, r]) => demirRenk.addColorStop(a, r));
  const agac = g.createLinearGradient(0, -5, 0, 5); [[0, '#a5744a'], [.4, '#7d5230'], [1, '#462b18']].forEach(([a, r]) => agac.addColorStop(a, r));
  kareEkle((t) => {
    const z = t - t0; g.clearRect(S[0] - n / 2, S[1] - n / 2 - 40, n, n);
    if (z > 470) { c.remove(); return false; }
    // kalkar (0-150), iner (150-235), sekip söner
    const q = z < 150 ? .85 + .35 * Math.sin(z / 150 * 1.5708) : z < 235 ? 1.2 * (1 - ((z - 150) / 85) ** 2.2) : .3 * Math.sin(Math.min(1, (z - 235) / 170) * 1.5708);
    if (z >= 235 && !vurdu) { vurdu = true; vur(); }
    g.save(); g.globalAlpha = sinirla(z / 90, 0, 1) * sinirla((470 - z) / 170, 0, 1); g.translate(P[0], P[1]); g.rotate(dur - yon * q); g.scale(1, -yon);
    g.shadowColor = '#000a'; g.shadowBlur = 7; g.shadowOffsetY = 4;
    g.fillStyle = agac; g.beginPath(); g.moveTo(-8, -3.4); g.quadraticCurveTo(30, -4.6, kol - 8, -3); g.lineTo(kol - 8, 3); g.quadraticCurveTo(30, 4.6, -8, 3.4); g.quadraticCurveTo(-11, 0, -8, -3.4); g.fill();
    g.fillStyle = demirRenk; g.beginPath(); // baş: bir ucu düz yüz, öbür ucu kama
    g.moveTo(kol - 12, -20); g.lineTo(kol + 11, -20); g.lineTo(kol + 13, -14); g.lineTo(kol + 9, -9); g.lineTo(kol + 9, 8); g.lineTo(kol + 3, 24); g.lineTo(kol - 4, 24); g.lineTo(kol - 10, 8); g.lineTo(kol - 10, -9); g.lineTo(kol - 14, -14); g.closePath(); g.fill();
    g.shadowColor = 'transparent'; g.strokeStyle = '#b9c5ca80'; g.lineWidth = 1; g.beginPath(); g.moveTo(kol - 9, -8); g.lineTo(kol - 9, 8); g.lineTo(kol - 3.5, 23); g.stroke();
    if (z > 215) { g.globalAlpha *= sinirla((420 - z) / 200, 0, 1); g.fillStyle = '#ff9a4a'; g.fillRect(kol - 12, -20.5, 23, 3); }
    g.restore();
  });
}
const vuruldu = (e, guc) => e.animate([{ scale: 1 }, { scale: 1 - .035 * guc, offset: .18 }, { scale: 1 + .03 * guc, offset: .5 }, { scale: 1 - .008 * guc, offset: .76 }, { scale: 1 }], { duration: 460, easing: 'ease-out' });

// ---------- olay sırası: her seferinde bir olay; birikirse biraz hızlanır ----------
const bekleyen = new Map(); // işi yolda olan sohbetler: kıvılcım varınca tutuşur
const kuyruk = []; let oynayan = false;
const olaylar = []; // sınama için son olaylar
function sirala(o) { kuyruk.push(o); yurut(); }
function yurut() {
  if (oynayan || !kuyruk.length) return;
  const o = kuyruk.shift(), hiz = 1 / (1 + Math.min(kuyruk.length, 6) * .15); oynayan = true;
  let bitti = false; const bit = () => { if (bitti) return; bitti = true; clearTimeout(emniyet); oynayan = false; setTimeout(yurut, 90); }, emniyet = setTimeout(bit, 6000);
  if (o.tur === 'is') isOyna(o, hiz, bit); else raporOyna(o, hiz, bit);
}
const yolSuresi = (p) => { let L = 0; for (let i = 1; i < p.length; i++) L += Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]); return sinirla(420 + L * 1.7, 620, 1250); };
function tutustur(kimlik) { if (bekleyen.delete(kimlik)) ciz(); }
function isOyna(o, hiz, bit) {
  const n = dugumler.get(o.kimlik);
  if (!n?.yol || document.hidden || azMi.matches) { tutustur(o.kimlik); return bit(); }
  const p = n.ince, S = p[0], yon = n.x < ocak.x ? -1 : 1;
  cekic(S, yon, () => {
    F.ek = Math.max(F.ek, .5); vuruldu(kok().govde, 1); sicra(kivilcim, S[0], S[1], 22, .9, Math.atan2(S[1] - ocak.y, S[0] - ocak.x) - yon * -.5);
    akis(kivilcim, p, { sure: yolSuresi(p) * hiz, us: 1.6, koz: 34, varis: () => { sicra(kivilcim, n.x + (n.x < ocak.x ? 26 : -26), n.y, 26, 1.05); vuruldu(n.govde, 2.4); n.T = Math.max(n.T, .3); tutustur(o.kimlik); bit(); } });
  });
}
function raporOyna(o, hiz, bit) {
  const n = dugumler.get(o.kimlik), s = o.satir && satirlar.get(o.satir);
  if (!n?.yol || document.hidden || azMi.matches) { if (s) satirYak(s); return bit(); }
  const p = [...n.ince].reverse(); vuruldu(n.govde, 1.2);
  akis(kivilcim, p, { sure: yolSuresi(p) * hiz, us: 1.55, rapor: true, varis: () => {
    F.yut = performance.now(); F.ek = Math.max(F.ek, .42); vuruldu(kok().govde, .7);
    if (!s || !ocak.inis || !altNokta.length) return bit();
    setTimeout(() => { // ocak yuttuğunu alt alana döker
      if (document.hidden || !ocak.inis) { satirYak(s); return bit(); }
      const k = harita.getBoundingClientRect(), A = alt.getBoundingClientRect();
      const yol = [...ocak.inis.ince.map(([x, y]) => [x + k.left, y + k.top - harita.scrollTop]).filter((q) => q[1] >= k.top && q[1] <= k.bottom), ...altNokta.map(([x, y]) => [x + A.left, y + A.top])];
      akis($('ust'), yol, { sure: yolSuresi(yol) * .8 * hiz, us: 1.7, koz: 12, varis: () => { const u = yol.at(-1); sicra($('ust'), u[0], u[1], 14, .6); satirYak(s); bit(); } });
    }, 330);
  } });
}
function satirYak(s) {
  clearTimeout(s.zaman); if (!s.d.classList.contains('bekler')) return;
  s.d.classList.remove('bekler'); if (azMi.matches) return;
  s.d.classList.add('dogdu'); setTimeout(() => s.d.classList.remove('dogdu'), 2600);
}

function olaylariBul(eski, yeni) {
  const once = new Map(eski.kartlar.map((k) => [k.kimlik, k])), l = [], simdiki = yeni.simdi, calisir = (d) => d === 'calisiyor' || d === 'soruyor';
  for (const [k, t] of bekleyen) if (performance.now() - t > 20000) bekleyen.delete(k);
  for (const k of yeni.kartlar) {
    if (k.rol !== 'alt') continue;
    const e = once.get(k.kimlik), is = k.gorevler[0];
    if (is && is.ts > (e?.gorevler[0]?.ts || 0) && simdiki - is.ts < 60000) {
      l.push({ ts: is.ts, tur: 'is', kimlik: k.kimlik, metin: is.metin });
      if (!e || !calisir(e.durum)) bekleyen.set(k.kimlik, performance.now());
    }
    if (e && calisir(e.durum) && k.durum === 'bosta') {
      const b = gun?.bitenler.find((x) => x.kimlik === k.kimlik && !satirlar.has(satirAd(x)) && simdiki - x.ts < 600000);
      l.push({ ts: simdiki, tur: 'rapor', kimlik: k.kimlik, metin: b?.metin || 'İş bitti', satir: b && satirAd(b) });
    }
  }
  l.sort((a, b) => a.ts - b.ts); olaylar.push(...l); if (olaylar.length > 50) olaylar.splice(0, olaylar.length - 50);
  if (l.length) yaz($('duyuru'), l.map((o) => { const k = yeni.kartlar.find((x) => x.kimlik === o.kimlik); return o.tur === 'is' ? `Şef, ${k.ad} sohbetine iş verdi: ${o.metin}` : `${k.ad} bitirdi: ${o.metin}`; }).join(' '));
  return l;
}

// ---------- açılış: ocak yanar, damarlar sırayla ısınır (en çok 1,2 sn; sayfa bu sırada kullanılabilir) ----------
function acilis() {
  const l = [...dugumler.values()].filter((n) => n.yol).sort((a, b) => Math.atan2(a.y - ocak.y, a.x - ocak.x) - Math.atan2(b.y - ocak.y, b.x - ocak.x));
  acildi = 1; sonKare = performance.now(); document.body.classList.add('acildi');
  if (azMi.matches || document.hidden) { acildi = 2; F.g = F.hedef; for (const n of l) n.T = n.hedef; return tik(); }
  F.ek = .45;
  for (const n of l) { n.tut = true; n.yol.classList.add('sonuk'); }
  const ara = 520 / Math.max(1, l.length);
  l.forEach((n, i) => setTimeout(() => {
    if (!n.yol) return; n.yol.classList.remove('sonuk');
    akis(kivilcim, n.ince, { sure: 430, us: 1.3, varis: () => { n.tut = false; } });
  }, 60 + i * ara));
  setTimeout(() => { for (const n of l) n.tut = false; }, 1100); setTimeout(() => { acildi = 2; onHazirlik(); hazirla(); }, 1500);
  tik();
}
// Ekran kartı her çizim türünü ilk kullanışta hazırlar ve bir an takılır. Hepsi bir kez görünmeden çizilir ki ilk gerçek olay akıcı olsun.
function onHazirlik() {
  if (azMi.matches || document.hidden) return;
  const k = el('div', 'onhazirlik'), m = el('div', 'satir dogdu'), y = el('span', 'yazi'), p = Array.from({ length: 30 }, (_, i) => [60 + i * 6, 120 + i]);
  k.setAttribute('aria-hidden', 'true'); y.append(el('b', '', 'a'), el('span', 'metin', 'a')); m.append(tuval(52), y); m.firstChild.className = 'boncuk'; k.append(m); document.body.append(k);
  const h = [...dugumler.values()].find((n) => n.cark.firstChild)?.cark.cloneNode(true); if (h) { k.append(h); h.animate([{ filter: 'brightness(1.9)' }, { opacity: 0, filter: 'brightness(.6)' }], 300); }
  for (const e of [...satirlar.values()].map((s) => s.e)) e.animate([{ transform: 'translateY(.02px)' }, { transform: 'none' }], 300);
  for (const n of dugumler.values()) n.govde.animate([{ scale: 1 }, { scale: 1.0004 }, { scale: 1 }], 300);
  cekic([130, 170], -1, () => {}, k); sicra(k, 100, 100, 8, .9);
  akis(k, p, { sure: 260, koz: 6 }); akis(k, p, { sure: 260, rapor: true, son: () => k.remove() });
  F.isin = performance.now() + 60;
}
// Boş vakitte ısı kademelerini önceden çizer; ısınma başlayınca kare düşmesin.
function hazirla() {
  const bos = window.requestIdleCallback || ((f) => setTimeout(() => f({ timeRemaining: () => 8 }), 120));
  bos((z) => {
    for (const n of dugumler.values()) if (n.doku && n !== kok()) for (let i = 0; i < KADEME.length; i++) if (!n.doku[i]) { demirAl(n, i); return hazirla(); }
  });
}

document.fonts?.ready.then(hepsiniCiz);
yenile();
