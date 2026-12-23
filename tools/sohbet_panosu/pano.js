'use strict';
// Bütün metinler textContent ile basılır; kayıttan gelen hiçbir şey HTML sayılmaz.
const DURUM = { calisiyor: 'Çalışıyor', soruyor: 'Sana soru soruyor', hata: 'Hata', bilinmiyor: 'Bilinmiyor', bosta: 'Boşta' };
const GRUPLAR = [
  ['calisiyor', 'Çalışanlar'], ['soruyor', 'Cevabını bekleyenler'], ['hata', 'Hata verenler'],
  ['bilinmiyor', 'Durumu bilinmeyenler'], ['bosta', 'Boştakiler'],
];
const ADIM = { bitti: 'Bitti', suruyor: 'Sürüyor', bekliyor: 'Bekliyor', bilinmiyor: 'Belirsiz' };

const $ = (k) => document.getElementById(k);
const liste = $('liste'), ayrinti = $('ayrinti');
const kartlar = new Map(); // kimlik -> düğme
const gruplar = new Map();
let veri = null, sonBasari = 0, fark = 0;
let secili = null, sabit = false, ustZaman = 0, ayrintiIzi = '';

function el(ad, sinif, metin) {
  const e = document.createElement(ad);
  if (sinif) e.className = sinif;
  if (metin !== undefined) e.textContent = metin;
  return e;
}
const simdi = () => Date.now() + fark;
function sure(ts) {
  if (!ts) return '';
  const dk = Math.floor(Math.max(0, simdi() - ts) / 60000);
  if (dk < 1) return '1 dakikadan az';
  if (dk < 60) return `${dk} dk`;
  const sa = Math.floor(dk / 60);
  if (sa < 24) return dk % 60 && sa < 6 ? `${sa} sa ${dk % 60} dk` : `${sa} sa`;
  return `${Math.floor(sa / 24)} gün`;
}
function saat(ts) {
  if (!ts) return '';
  const t = new Date(ts), s = t.toLocaleTimeString('tr-TR', { hour: '2-digit', minute: '2-digit' });
  return t.toDateString() === new Date(simdi()).toDateString() ? s
    : `${t.toLocaleDateString('tr-TR', { day: 'numeric', month: 'long' })} ${s}`;
}
const yaz = (e, metin) => { if (e.textContent !== metin) e.textContent = metin; };

function sec(kimlik) {
  if (secili === kimlik) return;
  secili = kimlik;
  for (const [k, e] of kartlar) e.classList.toggle('secili', k === kimlik);
  ayrintiCiz();
}

function kartYap(kimlik) {
  const e = el('button', 'kart');
  e.type = 'button';
  e.append(el('span', 'ad'), el('span', 'durum'), el('span', 'ozet'), el('span', 'acik-soru'));
  // Fareyle üzerinden hızla geçilen kartlar seçimi değiştirmesin.
  e.addEventListener('pointerenter', (o) => {
    if (o.pointerType !== 'mouse' || sabit) return;
    clearTimeout(ustZaman); ustZaman = setTimeout(() => sec(kimlik), 120);
  });
  e.addEventListener('pointerleave', () => clearTimeout(ustZaman));
  e.addEventListener('focus', () => { if (e.matches(':focus-visible') && !sabit) sec(kimlik); });
  e.addEventListener('click', () => {
    clearTimeout(ustZaman);
    sabit = !(sabit && secili === kimlik);
    sec(kimlik); isaretle(); ayrintiCiz();
  });
  return e;
}
function isaretle() { for (const [k, e] of kartlar) e.setAttribute('aria-pressed', String(sabit && k === secili)); }

function ciz() {
  const sirali = [...veri.kartlar].sort((a, b) =>
    (a.rol !== 'ana') - (b.rol !== 'ana') || !a.soru - !b.soru || (b.beri || 0) - (a.beri || 0));
  const odak = document.activeElement;
  const kalan = new Set();
  for (const [durum, baslik] of GRUPLAR) {
    let g = gruplar.get(durum);
    if (!g) {
      g = { kutu: el('section'), ic: el('div', 'kartlar') };
      g.kutu.append(el('h2', '', baslik), g.ic); gruplar.set(durum, g); liste.append(g.kutu);
    }
    const buGrup = sirali.filter((k) => k.durum === durum);
    g.kutu.hidden = !buGrup.length;
    buGrup.forEach((k, i) => {
      let e = kartlar.get(k.kimlik);
      if (!e) { e = kartYap(k.kimlik); kartlar.set(k.kimlik, e); }
      kalan.add(k.kimlik);
      e.className = `kart ${k.durum}${k.kimlik === secili ? ' secili' : ''}`;
      const [ad, d, ozet, soru] = e.children;
      yaz(ad, k.rol === 'ana' ? `${k.ad} (ana sohbet)` : k.ad);
      yaz(d, [DURUM[k.durum], sure(k.beri)].filter(Boolean).join(' · '));
      yaz(ozet, k.ozet);
      yaz(soru, k.durum === 'bosta' && k.soru ? 'Cevaplanmamış sorusu var' : '');
      if (g.ic.children[i] !== e) g.ic.insertBefore(e, g.ic.children[i] || null);
    });
  }
  for (const [k, e] of kartlar) if (!kalan.has(k)) { e.remove(); kartlar.delete(k); }
  if (odak?.classList?.contains('kart') && odak.isConnected && document.activeElement !== odak) odak.focus({ preventScroll: true });

  if (!kalan.has(secili)) {
    sabit = false;
    const ilk = GRUPLAR.flatMap(([d]) => sirali.filter((k) => k.durum === d))[0];
    secili = null; if (ilk) sec(ilk.kimlik);
  }
  isaretle();
  const say = (d) => veri.kartlar.filter((k) => k.durum === d).length;
  yaz($('sayim'), [['calisiyor', 'çalışıyor'], ['soruyor', 'soru soruyor'], ['hata', 'hata verdi'], ['bilinmiyor', 'bilinmiyor'], ['bosta', 'boşta']]
    .filter(([d]) => say(d) || d === 'calisiyor').map(([d, a]) => `${say(d)} ${a}`).join(', '));
  ayrintiCiz();
}

function ayrintiCiz() {
  const k = veri?.kartlar.find((x) => x.kimlik === secili);
  if (!k) { ayrinti.replaceChildren(); ayrintiIzi = ''; return; }
  const ust = [DURUM[k.durum], sure(k.beri)].filter(Boolean).join(' · ');
  const hareket = k.durum === 'calisiyor' && k.sonHareket ? `Son hareket: ${sure(k.sonHareket)} önce` : '';
  const iz = JSON.stringify([k, ust, hareket, sabit]);
  if (iz === ayrintiIzi) return; // değişmediyse dokunma: kaydırma yeri korunur
  const ayniKart = ayrinti.dataset.kimlik === k.kimlik, yer = ayrinti.scrollTop;
  ayrintiIzi = iz; ayrinti.dataset.kimlik = k.kimlik;

  const p = [el('h3', '', k.baslik), el('p', 'ust', [ust, hareket].filter(Boolean).join('. '))];
  if (sabit) p.push(el('p', 'ust', 'Sabitlendi; bırakmak için karta yeniden tıkla.'));
  if (k.not) p.push(el('p', 'vurgu', k.not));
  if (k.durum === 'hata') p.push(el('p', 'vurgu', k.ozet));
  if (k.soru) p.push(el('h4', '', k.durum === 'soruyor' ? 'Sana sorduğu' : 'İşini bitirirken sorduğu (Şef üzerinden cevapladıysan burada görünmez)'), el('p', 'vurgu', k.soru));

  if (k.durum === 'calisiyor') p.push(el('h4', '', 'Şu an'), el('p', '', k.adim || 'Adımını yazmamış; bilinmiyor.'));

  const gorevEkle = () => {
    if (!k.gorevler.length) return;
    const ul = el('ul', 'tarihli');
    for (const g of k.gorevler) { const li = el('li'); li.append(el('span', '', saat(g.ts)), el('span', '', g.metin)); ul.append(li); }
    p.push(el('h4', '', k.gorevler.length > 1 ? 'Şef\'in verdiği son işler' : 'Şef\'in verdiği iş'), ul);
  };
  const adimEkle = () => {
    if (!k.adimlar.length) { p.push(el('h4', '', 'İş listesi'), el('p', 'soluk', 'Liste tutmamış.')); return; }
    const ul = el('ul');
    for (const a of k.adimlar) { const li = el('li', a.durum); li.append(el('span', '', ADIM[a.durum]), el('span', '', a.ad)); ul.append(li); }
    const calisan = k.durum === 'calisiyor' || k.durum === 'soruyor';
    p.push(el('h4', '', k.planEski ? 'Önceki işin listesi (şimdiki için liste yazmamış)' : calisan ? 'İş listesi' : 'Son iş listesi'), ul);
  };
  const raporEkle = () => p.push(el('h4', '', k.rapor && k.raporTs ? `Son raporu, ${saat(k.raporTs)}` : 'Son raporu'), el('p', k.rapor ? '' : 'soluk', k.rapor || 'Henüz rapor yok.'));

  if (k.durum === 'calisiyor' || k.durum === 'soruyor') { adimEkle(); gorevEkle(); raporEkle(); }
  else { raporEkle(); gorevEkle(); adimEkle(); }
  ayrinti.replaceChildren(...p);
  ayrinti.scrollTop = ayniKart ? yer : 0;
}

async function yenile() {
  try {
    const c = await fetch('durum.json', { cache: 'no-store', signal: AbortSignal.timeout(20000) });
    if (!c.ok) throw new Error(String(c.status));
    veri = await c.json();
    sonBasari = Date.now(); fark = veri.simdi - sonBasari;
    document.body.classList.remove('kopuk');
    yaz($('baglanti'), veri.uyarilar.join(' '));
    ciz();
  } catch {
    document.body.classList.add('kopuk');
    yaz($('baglanti'), sonBasari
      ? `Pano bağlantısı koptu. Aşağıdakiler ${saat(sonBasari + fark)} saatindeki bilgiler, şimdi değişmiş olabilir.`
      : 'Pano sunucusuna ulaşılamıyor. Panoyu yeniden aç.');
  }
  setTimeout(yenile, 2000);
}
document.addEventListener('keydown', (o) => { if (o.key === 'Escape' && sabit) { sabit = false; isaretle(); ayrintiCiz(); } });
yenile();
