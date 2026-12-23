// Sohbet panosu: Claude Code oturum kayıtlarını YALNIZ OKUR, 127.0.0.1'de sunar.
// Hiçbir kayda yazmaz, dışarı hiçbir şey göndermez. Kurulum gerekmez: node sunucu.mjs
import http from 'node:http';
import fs from 'node:fs';
import fsp from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const BURASI = path.dirname(fileURLToPath(import.meta.url));
const PROJE = path.resolve(BURASI, '..', '..');
// PORT: uygulamanın tarayıcı paneli, 4870 doluysa boş bir kapı verir.
const PORT = Number(process.env.PORT) || 4870;
const ADRES = `http://127.0.0.1:${PORT}/`;
const CLAUDE = path.join(os.homedir(), '.claude');
const MB = 1024 * 1024;
const EN_COK_GERI = 64 * MB; // iş listesi ararken dosyanın sonundan en çok bu kadar geri gidilir

const uyarilar = new Set();
const yok = () => null;

// ---------- küçük yardımcılar ----------
const ayniYol = (a, b) => !!a && !!b && path.resolve(a).toLowerCase() === path.resolve(b).toLowerCase();
const klasorAdi = (cwd) => cwd.replace(/[^A-Za-z0-9]/g, '-');

function duz(metin, sinir) {
  if (typeof metin !== 'string') return '';
  let t = metin
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/[*`#]+/g, '')
    .replace(/[\w.+-]+@[\w-]+\.[\w.]+/g, '(gizli)')
    .replace(/local_[0-9a-f-]{36}/g, 'başka bir sohbet')
    .replace(/\s+/g, ' ')
    .trim();
  if (t.length > sinir) t = t.slice(0, sinir).replace(/\s+\S*$/, '') + '…';
  return t;
}
// "senaryo.md", "13. bölüm" ya da "vb. " ortasından bölmez: ya büyük harf gelmeli ya da nokta gerçek bir sözcükten sonra durmalı.
const ilkCumle = (t) => (t.match(/^.*?(?:[.!?](?=\s+[A-ZÇĞİÖŞÜ])|(?<!(?:^|\s)(?:vb|vs|bkz|örn|yak))(?<=[a-zçğıöşü)"'])[.!?](?=\s))/) || [t])[0];

function pidYasiyor(pid) {
  try { process.kill(pid, 0); return true; } catch (e) { return e.code === 'EPERM'; }
}

// Dosya değişmediyse yeniden okumaz.
const jsonBellek = new Map();
async function jsonOku(dosya) {
  const st = await fsp.stat(dosya).catch(yok);
  if (!st) { jsonBellek.delete(dosya); return null; }
  const eski = jsonBellek.get(dosya);
  if (eski && eski.m === st.mtimeMs && eski.b === st.size) return eski.v;
  try {
    const v = JSON.parse(await fsp.readFile(dosya, 'utf8'));
    jsonBellek.set(dosya, { m: st.mtimeMs, b: st.size, v });
    return v;
  } catch { return eski?.v ?? null; } // tam yazılırken yakalandıysa bir önceki hâli
}

// ---------- uygulamanın oturum dosyaları (ad, bağ, tur başı ve sonu) ----------
async function altlar(kok, derinlik) {
  let l = [kok];
  for (let i = 0; i < derinlik; i++) {
    const s = await Promise.all(l.map(async (k) =>
      (await fsp.readdir(k, { withFileTypes: true }).catch(() => []))
        .filter((d) => d.isDirectory()).map((d) => path.join(k, d.name))));
    l = s.flat();
  }
  return l;
}
async function uygulamaKlasorleri() {
  const yerel = process.env.LOCALAPPDATA || '', gezici = process.env.APPDATA || '';
  const kokler = [
    ...(await altlar(path.join(yerel, 'Claude-Data'), 1)),
    path.join(gezici, 'Claude'),
    ...(await altlar(path.join(yerel, 'Packages'), 1))
      .filter((k) => /[\\/]Claude_/.test(k)).map((k) => path.join(k, 'LocalCache', 'Roaming', 'Claude')),
  ];
  return (await Promise.all(kokler.map((k) => altlar(path.join(k, 'claude-code-sessions'), 2)))).flat();
}
let klasorler = [], klasorZamani = 0;
async function oturumlar() {
  if (Date.now() - klasorZamani > 60000 || !klasorler.length) {
    klasorler = await uygulamaKlasorleri(); klasorZamani = Date.now();
  }
  const hepsi = new Map();
  for (const k of klasorler) {
    for (const ad of await fsp.readdir(k).catch(() => [])) {
      if (!/^local_[0-9a-f-]+\.json$/.test(ad)) continue;
      const o = await jsonOku(path.join(k, ad));
      if (!o?.sessionId) continue;
      const v = hepsi.get(o.sessionId);
      if (!v || (o.lastActivityAt || 0) > (v.lastActivityAt || 0)) hepsi.set(o.sessionId, o);
    }
  }
  return hepsi;
}

// ---------- çalışan programların kendi durum bildirimi ----------
async function canliDurumlar() {
  const k = path.join(CLAUDE, 'sessions'), sonuc = new Map();
  for (const ad of await fsp.readdir(k).catch(() => [])) {
    if (!/^\d+\.json$/.test(ad)) continue; // .key dosyalarına dokunulmaz
    const d = await jsonOku(path.join(k, ad));
    if (!d?.pid || !pidYasiyor(d.pid)) continue;
    const kimlik = d.hostSessionId || d.sessionId, v = sonuc.get(kimlik);
    if (!v || (d.startedAt || 0) > (v.startedAt || 0)) sonuc.set(kimlik, d);
  }
  return sonuc;
}

// ---------- konuşma kaydı (.jsonl) ----------
async function satirlar(dosya, bas, son, isle, sec) {
  const h = await fsp.open(dosya, 'r');
  let artik = Buffer.alloc(0), yer = bas;
  try {
    while (yer < son) {
      const parca = Buffer.allocUnsafe(Math.min(4 * MB, son - yer));
      const { bytesRead } = await h.read(parca, 0, parca.length, yer);
      if (!bytesRead) break;
      yer += bytesRead;
      let b = artik.length ? Buffer.concat([artik, parca.subarray(0, bytesRead)]) : parca.subarray(0, bytesRead);
      let i = 0, n;
      while ((n = b.indexOf(10, i)) !== -1) {
        const s = b.subarray(i, n); i = n + 1;
        if (!sec(s)) continue;
        try { isle(JSON.parse(s.toString('utf8'))); } catch { /* okunamayan satır atlanır */ }
      }
      artik = Buffer.from(b.subarray(i));
    }
  } finally { await h.close(); }
  return yer - artik.length; // yarım kalan son satır bir sonraki okumaya kalır
}

const bosDurum = () => ({ plan: null, ozet: null, sonAsistan: null, sonKisi: 0, sonInsan: 0, bekleyen: new Map(), sorular: new Map() });
const konusmaSatiri = (s) => s.includes('"type":"assistant"') || s.includes('"type":"user"');

function planUygula(d, girdi, ts) {
  if (Array.isArray(girdi.items)) {
    d.plan = { ts, adimlar: girdi.items.map((a) => ({ ad: String(a?.content ?? ''), durum: a?.status })) };
    return;
  }
  const a = d.plan?.adimlar;
  if (!a) return;
  if (girdi.advance) {
    const s = a.findIndex((x) => x.durum === 'in_progress');
    if (s >= 0) a[s].durum = 'completed';
    const y = a.findIndex((x) => x.durum === 'pending');
    if (y >= 0) a[y].durum = 'in_progress';
  }
  for (const n of girdi.done || []) if (a[n - 1]) a[n - 1].durum = 'completed';
  if (a[girdi.start - 1]) {
    for (const x of a) if (x.durum === 'in_progress') x.durum = 'pending';
    a[girdi.start - 1].durum = 'in_progress';
  }
}

// Uygulamanın kendi haberleri ve başka sohbetlerin mesajları da "user" satırıdır; kullanıcının yazdığı "human" taşır.
function insanMi(x) {
  if (x.origin) return x.origin.kind === 'human';
  const c = x.message?.content, m = typeof c === 'string' ? c : c?.find?.((p) => p?.type === 'text')?.text || '';
  return !x.isMeta && !m.trimStart().startsWith('<');
}

function satirIsle(d, x) {
  if (x.isSidechain || x.isCompactSummary) return; // uzun konuşmanın kendiliğinden özeti kullanıcı sözü değildir
  const icerik = x.message?.content, ts = Date.parse(x.timestamp) || 0;
  if (x.type === 'assistant') {
    d.sonAsistan = { ts, hata: x.isApiErrorMessage === true ? String(x.error || 'bilinmeyen') : null };
    for (const p of Array.isArray(icerik) ? icerik : []) {
      if (p?.type !== 'tool_use') continue;
      if (/ccd_turn__(update_plan|wrap_up)$/.test(p.name)) d.bekleyen.set(p.id, { ad: p.name, girdi: p.input || {}, ts });
      else if (p.name === 'AskUserQuestion') d.sorular.set(p.id, { ts, soru: p.input?.questions?.[0]?.question });
      else if (p.name === 'ExitPlanMode') d.sorular.set(p.id, { ts, soru: 'Hazırladığı planı onaylamanı bekliyor.' });
    }
  } else if (x.type === 'user') {
    const sonuclar = Array.isArray(icerik) ? icerik.filter((p) => p?.type === 'tool_result') : [];
    for (const p of sonuclar) {
      d.sorular.delete(p.tool_use_id);
      const c = d.bekleyen.get(p.tool_use_id);
      if (!c) continue;
      d.bekleyen.delete(p.tool_use_id);
      if (p.is_error) continue;
      if (c.ad.endsWith('update_plan')) planUygula(d, c.girdi, c.ts);
      else {
        d.ozet = { ts: c.ts, metin: c.girdi.recap, soru: c.girdi.ask, yarim: c.girdi.blocked === true };
        for (const a of d.plan?.adimlar || []) a.durum = 'completed'; // uygulama da kapanışta listeyi işaretler
      }
    }
    // Şef'ten gelen mesaj "isMeta" işaretlidir ama "origin" taşır; o da yeni bir iştir.
    if (!sonuclar.length && (!x.isMeta || x.origin)) {
      d.sonKisi = ts; d.sorular.clear();
      if (insanMi(x)) d.sonInsan = ts;
    }
  }
}

const kayitlar = new Map(); // sohbet kimliği -> { dosya, yer, d, m }
async function kayitDosyasi(o) {
  if (!o.cliSessionId) return null;
  for (const c of [o.cwd, o.originCwd, PROJE]) {
    if (!c) continue;
    const f = path.join(CLAUDE, 'projects', klasorAdi(c), o.cliSessionId + '.jsonl');
    if (fs.existsSync(f)) return f;
  }
  return null;
}
async function kayitOku(o) {
  const dosya = await kayitDosyasi(o);
  if (!dosya) return null;
  const st = await fsp.stat(dosya).catch(yok);
  if (!st) return null;
  let k = kayitlar.get(o.sessionId);
  if (!k || k.dosya !== dosya || st.size < k.yer) {
    for (let geri = 2 * MB; ; geri *= 4) { // önce küçük bir son parça; liste yoksa daha geriden
      const bas = Math.max(0, st.size - geri), d = bosDurum();
      const yer = await satirlar(dosya, bas, st.size, (x) => satirIsle(d, x), konusmaSatiri);
      k = { dosya, yer, d };
      if (d.plan || bas === 0 || geri >= EN_COK_GERI) break;
    }
    kayitlar.set(o.sessionId, k);
  } else if (st.size > k.yer) {
    k.yer = await satirlar(dosya, k.yer, st.size, (x) => satirIsle(k.d, x), konusmaSatiri);
  }
  k.m = st.mtimeMs;
  return k;
}

// ---------- Şef'in verdiği işler: gönderdiği mesajların kısa başlıkları ----------
const isler = new Map();     // hedef sohbet kimliği -> Map(çağrı kimliği -> { ts, metin })
const acilislar = new Map(); // yeni sohbet adı -> { ts, metin }
const taranan = new Map();   // dosya -> okunan yer
// Verilen iş, alan sohbetin kaydındaki aynı mesajla başından eşleştirilir; mesajın kendisi panoya gönderilmez.
const mesajIzi = (m) => String(m || '').replace(/\s+/g, ' ').trim().slice(0, 80);
const isSatiri = (s) => s.includes('"type":"assistant"') && (s.includes('"name":"SendMessage"') || s.includes('start_session"'));
function isIsle(x) {
  if (x.type !== 'assistant' || x.isSidechain) return;
  const ts = Date.parse(x.timestamp) || 0;
  for (const p of Array.isArray(x.message?.content) ? x.message.content : []) {
    if (p?.type !== 'tool_use') continue;
    const g = p.input || {};
    if (p.name === 'SendMessage' && /^local_/.test(g.to || '') && g.summary) {
      if (!isler.has(g.to)) isler.set(g.to, new Map());
      isler.get(g.to).set(p.id, { ts, metin: g.summary, iz: mesajIzi(g.message || g.content) });
    } else if (/ccd_session__start_session$/.test(p.name) && g.title) {
      acilislar.set(g.title, { ts, metin: g.title });
    }
  }
}
let tarama = null;
const isleriTara = (ana) => tarama ??= isleriOku(ana).finally(() => { tarama = null; });
async function isleriOku(ana) {
  try {
    for (const kimlik of [ana.cliSessionId, ...[...(ana.priorCliSessionIds || [])].reverse()]) {
      const f = await kayitDosyasi({ ...ana, cliSessionId: kimlik });
      const st = f && await fsp.stat(f).catch(yok);
      if (!st) continue;
      const bas = taranan.get(f) || 0;
      if (st.size > bas) taranan.set(f, await satirlar(f, bas, st.size, isIsle, isSatiri));
      else if (st.size < bas) taranan.set(f, 0);
    }
  } catch (e) { uyarilar.add('Şef\'in verdiği işlerin bir kısmı okunamadı.'); }
}

// ---------- arka plandaki yardımcılar ----------
async function yardimciZamani(k) {
  if (!k) return 0;
  const dir = path.join(k.dosya.slice(0, -6), 'subagents');
  let son = 0;
  for (const ad of await fsp.readdir(dir).catch(() => [])) {
    if (!ad.endsWith('.jsonl')) continue;
    son = Math.max(son, (await fsp.stat(path.join(dir, ad)).catch(yok))?.mtimeMs || 0);
  }
  return son;
}

const HATALAR = {
  rate_limit: 'Kullanım sınırına takıldı.', authentication_failed: 'Hesap girişi sorunlu.',
  billing_error: 'Ödeme ya da kredi sorunu var.', overloaded: 'Servis yoğun olduğu için durdu.',
  server_error: 'Servis hatası yüzünden durdu.',
};

async function kart(o, canli, cocukVar) {
  const k = await kayitOku(o).catch(yok);
  const d = k?.d || bosDurum();
  const simdi = Date.now();
  let durum, beri, not = '';
  const hata = d.sonAsistan?.hata && d.sonAsistan.ts >= d.sonKisi ? d.sonAsistan.hata : null;
  const soruAcik = [...d.sorular.values()].at(-1);
  const turSonu = o.lastTurnEdgeAt || o.lastActivityAt || null;

  if (canli?.status === 'waiting' || (canli?.status === 'busy' && soruAcik)) {
    durum = 'soruyor'; beri = canli.status === 'waiting' ? canli.statusUpdatedAt : soruAcik.ts;
  } else if (canli?.status === 'busy') {
    // Program, arka plandaki yardımcısı çalışırken de "busy" der; o zaman turu kapalı olabilir.
    const iz = Math.max(k?.m || 0, canli.statusUpdatedAt || 0, o.turnOpenAt ? 0 : await yardimciZamani(k));
    if (!o.turnOpenAt && simdi - iz > 10 * 60000) {
      durum = 'bilinmiyor'; beri = iz; not = 'Kayıtlar birbirini tutmuyor: program çalışıyor diyor ama uzun süredir hareket yok.';
    } else {
      durum = 'calisiyor'; beri = o.turnOpenAt || canli.statusUpdatedAt;
      if (!o.turnOpenAt) not = 'Arka plandaki yardımcısı çalışıyor.';
    }
  } else if (canli?.status === 'idle' || (!canli && !o.turnOpenAt)) {
    durum = hata ? 'hata' : 'bosta'; beri = turSonu;
  } else if (!canli) {
    durum = 'bilinmiyor'; beri = turSonu; not = 'Yarım kalmış bir işi var ama programı açık değil.';
  } else {
    durum = 'bilinmiyor'; beri = canli.statusUpdatedAt || null; not = 'Bildirdiği durumu pano tanımıyor.';
  }

  const calisiyor = durum === 'calisiyor' || durum === 'soruyor';
  const planEski = calisiyor && !!d.plan && !!o.turnOpenAt && d.plan.ts < o.turnOpenAt - 1000;
  const adimlar = (d.plan?.adimlar || []).map((a) => ({
    ad: duz(a.ad, 120),
    durum: { completed: 'bitti', in_progress: 'suruyor', pending: 'bekliyor' }[a.durum] || 'bilinmiyor',
  }));
  const adim = calisiyor && !planEski ? adimlar.find((a) => a.durum === 'suruyor')?.ad || '' : '';

  const verilen = [...(isler.get(o.sessionId)?.values() || [])];
  const acilis = o.spawnedFrom && (acilislar.get(o.spawnedFrom.title) || { ts: o.createdAt || 0, metin: o.spawnedFrom.title });
  if (acilis?.metin) verilen.push(acilis);
  const gorevler = verilen.sort((a, b) => b.ts - a.ts).slice(0, 3).map((g) => ({ ts: g.ts, metin: duz(g.metin, 140) }));

  // Uygulama raporu "özet ⏎ son mesaj" diye saklar; yalnız özet parçası alınır, mesaj gösterilmez.
  const uygRapor = !calisiyor && typeof o.lastTurnReport === 'string' ? o.lastTurnReport.split('⏎')[0] : '';
  const rapor = duz(uygRapor || d.ozet?.metin || (o.lastTurnReport || '').split('⏎')[0], 320);
  const raporTs = uygRapor ? turSonu : d.ozet?.ts || null;

  let soru = '';
  if (durum === 'soruyor') soru = duz(soruAcik?.soru, 220) ||
    (canli?.waitingFor === 'permission prompt' ? 'Bir işlem için iznini bekliyor.' : 'Bir izin ya da cevap bekliyor.') + ' Ne sorduğunu görmek için sohbeti aç.';
  // Biten turun sonunda sorulan soru gösterilmez: başka bir sohbetten cevaplanmış olabilir, pano bunu bilemez.

  let ozet;
  if (durum === 'soruyor') ozet = soru;
  else if (durum === 'hata') ozet = HATALAR[hata] || 'Bir hata yüzünden durdu.';
  else if (durum === 'bilinmiyor') ozet = not;
  else if (durum === 'calisiyor') ozet = adim || (gorevler[0] ? gorevler[0].metin : 'Adımlarını yazmamış; ne yaptığı bilinmiyor.');
  else ozet = rapor ? ilkCumle(rapor) : 'Henüz rapor yok.';

  const baslik = duz(o.title || o.spawnedFrom?.title || 'Adsız sohbet', 90);
  return {
    kimlik: o.sessionId, ad: duz(baslik.split(':')[0], 40), baslik, rol: o.spawnedFrom ? 'alt' : cocukVar ? 'ana' : 'ayri',
    // Ad sonradan değişse de haritadaki yeri değişmesin diye ilk ad ve açılış zamanı.
    konu: duz(o.spawnedFrom?.title || o.title || '', 120), acilis: o.createdAt || 0,
    durum, beri, ozet, not, soru, adim, adimlar, planEski, gorevler, rapor, raporTs, sonHareket: k?.m || o.lastActivityAt || null,
    // Son kapanışta sorulan soru; kullanıcı ondan sonra yazdıysa düşer. Yalnız Şef'inki gösterilir (bkz. topla).
    beklenen: soru ? { ts: beri, metin: soru } : d.ozet?.soru && d.ozet.ts > d.sonInsan ? { ts: d.ozet.ts, metin: duz(d.ozet.soru, 220) } : null,
  };
}

async function topla() {
  const hepsi = await oturumlar(), canli = await canliDurumlar();
  const projede = (o, adim = 0) => !!o && adim < 8 &&
    (ayniYol(o.cwd, PROJE) || ayniYol(o.originCwd, PROJE) || projede(hepsi.get(o.spawnedFrom?.sessionId), adim + 1));
  const secilen = [...hepsi.values()].filter((o) => !o.isArchived && projede(o));
  const analar = new Set(secilen.map((o) => o.spawnedFrom?.sessionId).filter(Boolean));
  for (const a of analar) { const o = hepsi.get(a); if (o) isleriTara(o); } // beklenmez, ilk taramada birkaç saniye sürebilir
  const kartlar = [];
  for (const o of secilen) kartlar.push(await kart(o, canli.get(o.sessionId), analar.has(o.sessionId)));
  const beklenen = kartlar.find((k) => k.rol === 'ana')?.beklenen || null;
  for (const k of kartlar) delete k.beklenen; // öteki sohbetlerin kapanış sorusunu Şef cevaplamış olabilir; pano bilemez
  const adSay = {};
  for (const k of kartlar) adSay[k.ad] = (adSay[k.ad] || 0) + 1;
  for (const k of kartlar) if (adSay[k.ad] > 1) k.ad = k.baslik;
  return {
    simdi: Date.now(), kartlar, beklenen,
    uyarilar: [...uyarilar, ...(kartlar.length ? [] : ['Bu projeye ait sohbet kaydı bulunamadı. Kayıtların yeri ya da biçimi değişmiş olabilir.'])],
  };
}

// ---------- bugün biten işler ----------
const gunler = new Map(); // dosya -> { bas, yer, d, bitenler }
const gunBasi = () => new Date().setHours(0, 0, 0, 0);

// Kayıtlar zamana göre sıralı: ikiye bölerek bugünün başladığı yere inilir, dosyanın tamamı okunmaz.
async function gunYeri(dosya, boy, bas) {
  const h = await fsp.open(dosya, 'r');
  const b = Buffer.allocUnsafe(MB);
  try {
    let alt = 0, ust = boy;
    while (ust - alt > MB) {
      const orta = Math.floor((alt + ust) / 2);
      let ts = null;
      for (let y = orta; y < ust && ts === null; y += b.length - 64) {
        const { bytesRead } = await h.read(b, 0, b.length, y);
        const m = /"timestamp":"([^"]{20,30})"/.exec(b.toString('latin1', 0, bytesRead));
        if (m) ts = Date.parse(m[1]);
      }
      if (ts !== null && ts < bas) alt = orta; else ust = orta;
    }
    return alt;
  } finally { await h.close(); }
}

function gunIsle(g, x, sef) {
  if (x.isSidechain || x.isCompactSummary) return;
  const oz = g.d.ozet, kisi = g.d.sonKisi;
  satirIsle(g.d, x);
  // Yeni işi yalnız bir kişi ya da başka bir sohbet başlatır; uygulamanın kendi haberleri süren işin devamıdır.
  if (g.d.sonKisi !== kisi && (x.origin?.kind === 'peer' || insanMi(x))) {
    if (!g.yarim && !(g.is?.ilk && !kisi)) g.is = x.origin?.from === sef ? { iz: mesajIzi(x.origin.body) } : null; // yarım kalan işe gelen cevap işin adını değiştirmez
    g.acik = false;
  }
  if (g.d.ozet === oz) return;
  if (g.acik) g.bitenler.pop(); // aynı işin kapanışı yinelendiyse sonuncusu geçerlidir
  g.yarim = g.d.ozet.yarim; g.acik = !g.yarim; // cevap bekleyerek durduysa iş bitmiş sayılmaz
  g.bitenler.push({ ts: g.d.ozet.ts, rapor: ilkCumle(duz(g.d.ozet.metin, 320)), is: g.is });
  if (g.yarim) g.bitenler.pop();
}

// Dosya adı, adres, klasör yolu ya da kod sözü geçen metin sade değildir.
const kodlu = (t) => /https?:|www\.|localhost|\d+\.\d+\.\d+\.\d+|[a-z]:\\|[\wçğıöşü-]+[\\/][\wçğıöşü-]+[\\/]|[\wçğıöşü-]\.(?:md|mjs|js|json|gd|tres|tscn|ldtk|py|cmd|ps1|css|html?|png|gif|jpe?g|mp4|txt|godot|exe)(?![\wçğıöşü])|\w_\w|\w\(\)/i.test(t) || /\b[a-z]+[A-Z]\w*/.test(t);
// Şef'in o işi verirken yazdığı başlık; yoksa raporun ilk cümlesi; o da sade değilse yalnız "İş bitti".
function isAdi(o, b) {
  const baslik = b.is?.ilk ? (acilislar.get(o.spawnedFrom?.title)?.metin || o.spawnedFrom?.title)
    : b.is && [...(isler.get(o.sessionId)?.values() || [])].filter((g) => g.iz === b.is.iz && g.ts <= b.ts).at(-1)?.metin;
  return [duz(baslik, 140), b.rapor].find((t) => t && !kodlu(t)) || 'İş bitti';
}

async function gunOku(o, bas) {
  const kimlikler = Object.entries(o.priorCliSessionLeftAt || {}).filter(([, t]) => t >= bas).map(([k]) => k);
  const tum = new Map();
  for (const kimlik of new Set([...kimlikler, o.cliSessionId])) {
    const f = await kayitDosyasi({ ...o, cliSessionId: kimlik });
    const st = f && await fsp.stat(f).catch(yok);
    if (!st || st.mtimeMs < bas) continue;
    let g = gunler.get(f);
    if (!g || g.bas !== bas || st.size < g.yer) {
      // Gece yarısından önce verilip bugün biten işin adı da bulunsun diye biraz geriden başlanır.
      const yer = Math.max(0, await gunYeri(f, st.size, bas) - 8 * MB);
      g = { bas, yer, d: bosDurum(), bitenler: [], acik: false, yarim: false, is: yer || o.priorCliSessionIds?.length ? null : { ilk: true } };
      gunler.set(f, g);
    }
    if (st.size > g.yer) g.yer = await satirlar(f, g.yer, st.size, (x) => gunIsle(g, x, o.spawnedFrom?.sessionId), konusmaSatiri);
    for (const b of g.bitenler) if (b.ts >= bas) tum.set(b.ts, b); // dallanan konuşma eski satırları kopyalar; bir kez sayılır
  }
  return [...tum.values()];
}

async function gunTopla() {
  const { kartlar } = await durum(), hepsi = await oturumlar(), bas = gunBasi();
  const bitenler = [];
  await tarama; // başlıklar okunmadan satır yazılmaz
  for (const k of kartlar) {
    const o = hepsi.get(k.kimlik);
    if (k.rol !== 'alt' || !o) continue;
    for (const b of await gunOku(o, bas).catch(() => [])) {
      // Kapanışını yazdı ama son sözünü bitirmedi: sohbet durunca görünür.
      if ((k.durum === 'calisiyor' || k.durum === 'soruyor') && b.ts >= (k.beri || 0)) continue;
      bitenler.push({ kimlik: k.kimlik, ts: b.ts, metin: isAdi(o, b) });
    }
  }
  return { simdi: Date.now(), bas, bitenler: bitenler.sort((a, b) => b.ts - a.ts).slice(0, 8) };
}
let gunSon = null, gunZaman = 0, gunSuren = null;
function gun() {
  if (gunSon && Date.now() - gunZaman < 5000) return Promise.resolve(gunSon);
  return gunSuren ??= durum().then(async () => {
    const iz = sonIz, v = await gunTopla();
    if (iz === sonIz) { gunSon = v; gunZaman = Date.now(); }
    return v;
  }).finally(() => { gunSuren = null; });
}

let son = null, sonZaman = 0, suren = null, sonIz = '';
function durum() {
  if (son && Date.now() - sonZaman < 900) return Promise.resolve(son);
  return suren ??= topla().then((v) => {
    const iz = v.kartlar.map((k) => k.kimlik + k.durum).join();
    if (iz !== sonIz) { sonIz = iz; gunSon = null; } // biri başladı ya da durdu: bitenler hemen yeniden okunur
    son = v; sonZaman = Date.now(); return v;
  }).finally(() => { suren = null; });
}

// ---------- sunucu ----------
const DOSYALAR = { '/': ['index.html', 'text/html'], '/ocak.css': ['ocak.css', 'text/css'], '/ocak.js': ['ocak.js', 'text/javascript'], '/hareket.js': ['hareket.js', 'text/javascript'],
  '/liste.html': ['liste.html', 'text/html'], '/pano.css': ['pano.css', 'text/css'], '/pano.js': ['pano.js', 'text/javascript'] };
const sunucu = http.createServer(async (istek, yanit) => {
  yanit.setHeader('Cache-Control', 'no-store');
  yanit.setHeader('X-Content-Type-Options', 'nosniff');
  yanit.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
  yanit.setHeader('Content-Security-Policy', "default-src 'self'; img-src 'self' data:; base-uri 'none'; form-action 'none'");
  // Başka bir site bu adresi kendi adıyla açıp okuyamasın.
  if (![`127.0.0.1:${PORT}`, `localhost:${PORT}`].includes(istek.headers.host)) { yanit.writeHead(403).end(); return; }
  const yol = (istek.url || '/').split('?')[0];
  try {
    if (yol === '/durum.json') {
      const v = JSON.stringify(await durum());
      yanit.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8', 'X-Sohbet-Panosu': '1' }).end(v);
    } else if (yol === '/gun.json') {
      const v = JSON.stringify(await gun());
      yanit.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' }).end(v);
    } else if (DOSYALAR[yol]) {
      const [ad, tur] = DOSYALAR[yol];
      yanit.writeHead(200, { 'Content-Type': tur + '; charset=utf-8' }).end(await fsp.readFile(path.join(BURASI, ad)));
    } else yanit.writeHead(404).end();
  } catch (e) {
    console.error('Okuma hatası:', e?.message);
    if (!yanit.headersSent) yanit.writeHead(500);
    yanit.end();
  }
});

const ac = () => { if (process.argv.includes('--ac')) spawn('explorer.exe', [ADRES], { detached: true, stdio: 'ignore' }).unref(); };
sunucu.on('listening', () => { console.log(`Sohbet panosu açık: ${ADRES}`); ac(); });
sunucu.on('error', async (e) => {
  if (e.code !== 'EADDRINUSE') { console.error(e.message); process.exit(1); }
  const pano = await fetch(ADRES + 'durum.json').then((r) => r.headers.get('x-sohbet-panosu') === '1').catch(() => false);
  if (pano) { console.log(`Pano zaten açık: ${ADRES}`); ac(); process.exit(0); }
  console.error(`${PORT} numaralı kapıyı başka bir program kullanıyor.`);
  process.exit(1);
});
sunucu.listen(PORT, '127.0.0.1');
