"""Builds the single-page copy of the design documents.
Usage: python tools/docs_page/build.py <output.html>"""
import html, re, sys, datetime, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
D = ROOT / "design"
AY = "Ocak Şubat Mart Nisan Mayıs Haziran Temmuz Ağustos Eylül Ekim Kasım Aralık".split()
VIEWS = {"tasarim.md": "oynanis", "kararlar.md": "kararlar", "senaryo.md": "senaryo", "yol-haritasi.md": "yol-haritasi"}


def inline(t):
    keep = []
    def stash(s):
        keep.append(s); return "\0%d\0" % (len(keep) - 1)
    t = re.sub(r"`([^`]+)`", lambda m: stash("<code>%s</code>" % html.escape(m[1])), t)
    def link(m):
        name, url = inline(m[1]), m[2]
        if url.startswith("http"):
            return stash('<a href="%s">%s</a>' % (html.escape(url, True), name))
        view = VIEWS.get(url.split("#")[0].split("/")[-1])
        return stash('<a href="#%s">%s</a>' % (view, name) if view else name)
    t = re.sub(r"\[([^\]]+)\]\(((?:[^()\s]|\([^)]*\))+)\)", link, t)
    t = html.escape(t, False)
    t = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", t)
    t = re.sub(r"(?<![\w*])\*([^*\s][^*]*?)\*(?!\w)", r"<i>\1</i>", t)
    while "\0" in t:
        t = re.sub("\0(\\d+)\0", lambda m: keep[int(m[1])], t)
    return t


def cells(line):
    return [c.strip() for c in line.strip().strip("|").split("|")]


def convert(md, prefix, heads):
    L, out, i = md.replace("\r", "").split("\n"), [], 0
    item = re.compile(r"^(\s*)([-*]|\d+\.)\s+(.*)")
    def lists(i, ind):
        tag = "ol" if item.match(L[i])[2][0].isdigit() else "ul"
        s = "<%s>" % tag
        if tag == "ol" and int(item.match(L[i])[2][:-1]) != 1:
            s = '<ol start="%s">' % item.match(L[i])[2][:-1]
        while i < len(L):
            m = item.match(L[i])
            if not m or len(m[1]) < ind or (len(m[1]) == ind and m[2][0].isdigit() != (tag == "ol")): break
            txt = re.sub(r"^\[(x|~| )\]\s", lambda k: "<mark class=%s>%s</mark> " % {"x": ("ok", "bitti"), "~": ("on", "sürüyor"), " ": ("no", "başlamadı")}[k[1]], m[3])
            tagm = re.match(r"(<mark.*?</mark> )(.*)", txt)
            s += "<li>" + (tagm[1] + inline(tagm[2]) if tagm else inline(txt)); i += 1
            while i < len(L) and L[i].strip():
                n = item.match(L[i])
                if n and len(n[1]) > ind:
                    sub, i = lists(i, len(n[1])); s += sub
                elif n: break
                elif L[i].startswith(" "): s += " " + inline(L[i].strip()); i += 1
                else: break
            s += "</li>"
        return s + "</%s>" % tag, i
    while i < len(L):
        l = L[i]
        if not l.strip(): i += 1; continue
        m = re.match(r"^(#+) (.*)", l)
        if m:
            n = len(m[1])
            if n > 1:
                hid = "%s-%d" % (prefix, len(heads)); heads.append((n, hid, m[2]))
                out.append('<h%d id="%s">%s</h%d>' % (n, hid, inline(m[2]), n))
            i += 1; continue
        if re.match(r"^-{3,}$", l): out.append("<hr>"); i += 1; continue
        if l.startswith("|") and i + 1 < len(L) and re.match(r"^\|[\s:|-]+$", L[i + 1]):
            h = cells(l); i += 2; rows = []
            while i < len(L) and L[i].startswith("|"): rows.append(cells(L[i])); i += 1
            head = "<thead><tr>%s</tr></thead>" % "".join("<th>%s</th>" % inline(c) for c in h) if any(h) else ""
            body = "".join("<tr>%s</tr>" % "".join('<td%s>%s</td>' % (' data-l="%s"' % html.escape(re.sub(r"[*`]", "", h[k]), True) if k < len(h) and h[k] else "", inline(c)) for k, c in enumerate(r)) for r in rows)
            out.append('<div class="scroll"><table%s>%s<tbody>%s</tbody></table></div>' % (' class="stack"' if len(h) > 2 else "", head, body)); continue
        if l.startswith(">"):
            q = []
            while i < len(L) and L[i].startswith(">"): q.append(inline(L[i][1:].strip())); i += 1
            out.append("<blockquote>%s</blockquote>" % "<br>".join(q)); continue
        if item.match(l):
            s, i = lists(i, len(item.match(l)[1])); out.append(s); continue
        p = []
        while i < len(L) and L[i].strip() and not re.match(r"^(#+ |\||>|-{3,}$)", L[i]) and not item.match(L[i]): p.append(inline(L[i].strip())); i += 1
        out.append("<p>%s</p>" % "<br>".join(p))
    return "\n".join(out)


def read(p): return (D / p).read_text(encoding="utf-8").replace("\r", "")


t = read("oynanis/tasarim.md")
a, b = t.index("## Kavramlar"), t.index("## 1. Bir koşu")
y = read("yol-haritasi.md")
y = y[:y.index("## 19 Aralık'ta değişti: eski bölümler")] + "Yol haritasının 18 Aralık'tan kalan eski bölümleri bu kopyaya alınmadı; bilgisayardaki dosyada duruyor.\n"
docs = [("kavramlar", "Kavramlar", t[a:b].replace("## Kavramlar\n", "", 1)), ("oynanis", "Oynanış", t[:a] + t[b:]),
        ("senaryo", "Senaryo", read("story/senaryo.md")), ("yol-haritasi", "Yol haritası", y), ("kararlar", "Kararlar", read("oynanis/kararlar.md"))]
TITLES = {"kavramlar": "Kavramlar", "oynanis": "Oynanış tasarımı", "senaryo": "Demirci Çırağı", "yol-haritasi": "Yol haritası", "kararlar": "Oynanış kararları"}
HERO = """<div class="fate"><section class="stay"><h2>Ölünce kalır</h2><ul><li>Demir</li><li>Ustalık</li><li>Damgalar</li><li>Silahlar ve vuruşlar</li><li>Açılan bölgeler</li></ul></section>
<section class="go"><h2>Ölünce gider</h2><ul><li>Kıvılcım</li><li>Totemler</li><li>Bölgede gelinen yer</li><li>Odaların dizilişi</li></ul></section></div>"""
now = datetime.date.today()
nav = main = ""
for key, name, md in docs:
    heads = []; body = convert(md, key, heads)
    toc = "".join('<li class="l%d"><a href="#%s" data-jump="%s">%s</a></li>' % (n, key, h, inline(x)) for n, h, x in heads)
    nav += '<a href="#%s" id="tab-%s">%s</a>' % (key, key, name)
    main += '<article id="v-%s"%s><h1>%s</h1>%s<details class="toc"><summary>Bu belgedeki bölümler</summary><ul>%s</ul></details>%s</article>\n' % (key, "" if key == "kavramlar" else " hidden", TITLES[key], HERO if key == "kavramlar" else "", toc, body)
tpl = (pathlib.Path(__file__).parent / "template.html").read_text(encoding="utf-8")
pathlib.Path(sys.argv[1]).write_text(tpl.replace("{{NAV}}", nav).replace("{{MAIN}}", main).replace("{{DATE}}", "%d %s %d" % (now.day, AY[now.month - 1], now.year)), encoding="utf-8", newline="\n")
print("ok", len(main))
