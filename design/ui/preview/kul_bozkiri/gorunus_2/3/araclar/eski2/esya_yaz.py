# eski çadır çizimini yeni palete ve yeni boyamaya taşır
s = open("eski/esya.js", encoding="utf-8").read(); i = s.index("{const W=430,H=320,G=304"); j = s.index(" // duman: ince"); c = s[i:j] + "}"
def d(a, b):
    global c
    assert c.count(a) >= 1, a[:70]; c = c.replace(a, b)
d("(N(x,y,7,7,47)-.5)*.5;if(q<1)return null", "(N(x,y,9,9,47)-.5)*1.1+(N(x,y,3,3,48)-.5)*.35;if(q<1)return null")
d("const q=Math.hypot((x-a)/r1,(y-b)/r2);if(q<1.45)ek-=.22*(1.45-q)", "const q=Math.hypot((x-a)/r1,(y-b)/r2)+(N(x,y,9,9,47)-.5)*1.1+(N(x,y,3,3,48)-.5)*.35;if(q<1.55){ek-=.55*kis((1.55-q)/.4);z-=2.5*(1.55-q)}")
d("for(let y=-r2-4;y<=r2+4;y++)for(let x=-r1-4;x<=r1+4;x++)if((x/(r1+3))**2+(y/(r2+3))**2<1)t.koy(a+x,b+y,karis(C.kafes[0],C.kalintiPus,.12));", "for(let y=-r2*1.6|0;y<=r2*1.6;y++)for(let x=-r1*1.6|0;x<=r1*1.6;x++)if((x/(r1*1.55))**2+(y/(r2*1.55))**2<1)t.koy(a+x,b+y,karis(P.kece[0],P.derin,kis(.35-y/r2*.2)));")
d("DL=[[92,238,13,17],[172,142,9,12]]", "DL=[[88,240,17,21],[176,146,12,15],[120,262,7,8]]")
open("cadir.inc.js", "w", encoding="utf-8").write(c)
