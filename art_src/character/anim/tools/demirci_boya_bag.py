"""Alın bağının pikselleri: baş katmanında koyu saçın ayırdığı uzun ince kızıl şerit. Kulak, boyun ve saçın arasından görünen alın dışarıda kalır; şeridin parlak ön ucu içeride.

bag(im, cokgen) → {(x, y)}. cokgen: şerit yüze değiyorsa ya da kare kesikse elle verilen sınır (KESIK).
"""
import colorsys, math
from PIL import Image, ImageDraw
hsv=lambda c: colorsys.rgb_to_hsv(*(v/255 for v in c))
def parcalar(im,esik=.30):
    p=im.load(); k=im.getbbox(); P={(x,y):p[x,y][:3] for y in range(k[1],k[3]) for x in range(k[0],k[2]) if p[x,y][3]>7}; kal={n for n,c in P.items() if max(c)/255>esik and hsv(c)[1]>.30}; R=[]
    while kal:
        g=[kal.pop()]
        for x,y in g:
            for a,e in ((1,0),(-1,0),(0,1),(0,-1)):
                n=(x+a,y+e)
                if n in kal: kal.remove(n); g.append(n)
        R.append(g)
    return P,R
def bicim(g):                                                   # uzunluk, kalinlik, egim
    n=len(g); mx=sum(x for x,_ in g)/n; my=sum(y for _,y in g)/n; a=sum((x-mx)**2 for x,_ in g)/n; b=sum((y-my)**2 for _,y in g)/n; c=sum((x-mx)*(y-my) for x,y in g)/n; t=math.hypot((a-b)/2,c); l1=(a+b)/2+t; l2=max(.08,(a+b)/2-t); return math.sqrt(12*l1),math.sqrt(12*l2)
def serit(im,en_az=30):
    """esik, serit yuzden kopana kadar yukseltilir; sonra seridin koyu kenari (1 piksel) geri eklenir"""
    son=None
    for e in (.30,.34,.38,.42,.46,.50,.54,.58,.62,.66):
        P,R=parcalar(im,e); q=[]
        for g in R:
            if len(g)<30: continue
            u,k=bicim(g); kiz=sum(hsv(P[n])[1]>.52 and hsv(P[n])[0]<.075 for n in g)/len(g); q.append((u/k*(kiz+.05)*min(1,len(g)/90),g,u,k,e,kiz))
        q.sort(key=lambda z:-z[0]); son=son or (P,q)
        if q and q[0][0]>1.9 and q[0][2]>=en_az and q[0][3]<13: son=(P,q); break
    P,q=son
    if q and q[0][4]>.30:
        g=set(q[0][1])
        for tur in range(2):
            ek=[n for n in P if n not in g and max(P[n])/255>.30 and hsv(P[n])[1]>.45 and max(P[n])/255<=q[0][4]+.04 and sum((n[0]+a,n[1]+b) in g for a in (-1,0,1) for b in (-1,0,1))>=3]; g|=set(ek)
        q[0]=(q[0][0],list(g))+q[0][2:]
    return P,q
def uydur(D):                                                   # v = a u^2 + b u + c, aykiri noktalar atilarak
    D=list(D)
    for tur in range(6):
        S=[sum(u**k for u,_ in D) for k in range(5)]; R=[sum(v*u**k for u,v in D) for k in range(3)]
        m=[[S[4],S[3],S[2],R[2]],[S[3],S[2],S[1],R[1]],[S[2],S[1],S[0],R[0]]]
        for i in range(3):
            j=max(range(i,3),key=lambda r:abs(m[r][i])); m[i],m[j]=m[j],m[i]
            for r in range(3):
                if r!=i: f=m[r][i]/m[i][i]; m[r]=[x-f*y for x,y in zip(m[r],m[i])]
        a,b,c=(m[i][3]/m[i][i] for i in range(3)); e=[(abs(v-(a*u*u+b*u+c)),u,v) for u,v in D]; y=[(u,v) for q,u,v in e if q<=1.3]
        if len(y)==len(D) or len(y)<8: break
        D=y
    return lambda u:a*u*u+b*u+c
def bag(im,cokgen=None):
    """alin baginin pikselleri: serit + egriye gore kirpma (sacin arasindaki alin parcasi disarida) + koyu arka uc"""
    if not im.getbbox(): return set()
    k=im
    if cokgen: m=Image.new("L",im.size); ImageDraw.Draw(m).polygon(cokgen,fill=255,outline=255); k=Image.new("RGBA",im.size); k.paste(im,(0,0),Image.composite(im.getchannel("A"),Image.new("L",im.size),m))
    P,q=serit(k,18 if cokgen else 30)
    if not q: return set()
    g=q[0][1]; n=len(g); mx=sum(x for x,_ in g)/n; my=sum(y for _,y in g)/n; a=sum((x-mx)**2 for x,_ in g)/n; b=sum((y-my)**2 for _,y in g)/n; c=sum((x-mx)*(y-my) for x,y in g)/n; t=.5*math.atan2(2*c,a-b); ux,uy=math.cos(t),math.sin(t)
    p=im.load(); ten=[(x,y) for y in range(im.height) for x in range(im.width) if p[x,y][3]>7 and max(p[x,y][:3])>190 and (x,y) not in set(g)]; tx,ty=(sum(x for x,_ in ten)/len(ten),sum(y for _,y in ten)/len(ten)) if len(ten)>40 else (mx,my+20)
    if (tx-mx)*-uy+(ty-my)*ux<0: ux,uy=-ux,-uy
    yer=lambda n:((n[0]-mx)*ux+(n[1]-my)*uy,-(n[0]-mx)*uy+(n[1]-my)*ux); K={}
    for n in g: u,v=yer(n); K.setdefault(round(u),[]).append(v)
    ust=uydur((u,min(v)) for u,v in K.items()); kal=sorted(max(v)-min(v) for v in K.values()); T=kal[len(kal)//2]; uc0,uc1=min(K),max(K); alt=uydur((u,max(v)) for u,v in K.items()); ic=lambda n:(lambda u,v:-1.8<=v-ust(u) and v<=max(ust(u)+T,alt(u),alt(uc1)-1.5 if u>uc1-7 else -99,alt(uc0)-1.5 if u<uc0+7 else -99)+1.0)(*yer(n)); S={n for n in g if ic(n)}
    h=list(S)
    for x,y in h:                                                 # koyu arka uc: serit boyunca kizil pikseller
        for a in (-1,0,1):
            for b in (-1,0,1):
                n=(x+a,y+b)
                if n in P and n not in S:
                    z=hsv(P[n]); u=yer(n)[0]
                    if z[2]>.30 and z[1]>.50 and (z[0]<.06 or z[0]>.95) and ic(n) and uc0-14<u<uc1+14 and (z[2]<.80 or uc0<=u<=uc1): S.add(n); h.append(n)
    return S
KESIK={"hurt:0":[(258,280),(272,284),(292,291),(306,302),(304,313),(290,313),(286,304),(276,297),(258,291)],"death:7":[(236,424),(236,404),(242,390),(252,381),(262,377),(263,382),(256,390),(250,396),(247,406),(243,424)],"wall_catch:4":[(290,166),(312,168),(338,178),(336,186),(318,181),(306,177),(290,177)],
       "heavy_windup:3":[(187,273),(211,273),(211,281),(187,284)],"heavy:0":[(199,300),(210,287),(224,278),(224,287),(212,294),(204,300)],"plunge:3":[(204,250),(204,258),(192,272),(190,284),(189,299),(182,299),(182,282),(188,264)],"heavy_windup:2":[(176,300),(176,292),(200,277),(204,284),(190,292)]}
