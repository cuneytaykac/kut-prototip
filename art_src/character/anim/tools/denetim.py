# Savunma katmanlarının denetim görseli ve sayıları. kullanım: denetim.py <katman_klasoru> <cikti.png>
import json,sys
from PIL import Image,ImageDraw,ImageFont
D,out=sys.argv[1:3]; J=json.load(open(D+'/kalkan.json')); K=J['kareler']; O=J['sira']; F=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',20); B=(40,30,360,342); w,h=640,624
def im(i,off=(),only=None):
    q=Image.new('RGBA',(455,368)); on=O if K[i]['kalkan_onde'] else ['kalkan']+[t for t in O if t!='kalkan']
    for t in on:
        if t not in off and (only is None or t==only): q.alpha_composite(Image.open(f'{D}/{t}/{i:02d}.png'))
    return q
bad=sum(im(i).tobytes()!=Image.open(f'{D}/birlikte/{i:02d}.png').tobytes() for i in range(len(K))); tot=dif=0
for i,k in enumerate(K[:19]):
    n=k['poz']
    if not n.isdigit() or n=='00': continue
    a=Image.open(f'block_temiz/{n}.png').convert('RGBA').load(); b=im(i).load(); M=[Image.open(f'{D}/{t}/{i:02d}.png').getchannel('A').load() for t in('kalkan','kilic','kor','yuz','efekt')]
    for y in range(368):
        for x in range(455):
            if any(m[x,y] for m in M) or not b[x,y][3]: continue
            tot+=1; dif+=not a[x,y][3] or max(abs(a[x,y][c]-b[x,y][c]) for c in range(3))>12
print('katman birleşimi farklı kare:',bad,'| kaynakla fark:',dif,'/',tot,f'%{100*dif/tot:.2f}')
s=Image.new('RGB',(7*w,5*(h+28)),(54,66,62)); d=ImageDraw.Draw(s)
def put(c,q,t):
    x,y=c%7*w,c//7*(h+28); q=q.crop(B).resize((w,h),0); s.paste(q,(x,y+28),q); d.text((x+8,y+2),t,font=F,fill=(255,230,120))
for i,k in enumerate(K): put(i,im(i),f"{i:02d}  poz {k['poz']}  {k['ms']} ms")
for c,(t,q) in enumerate([('09 kalkansız',im(9,('kalkan',))),('09 külahsız',im(9,('kulah',))),('09 kuşaksız, kılıçsız',im(9,('kusak','kilic'))),('12 kuşaksız',im(12,('kusak','efekt'))),('09 yalnız kaftan',im(9,only='kaftan')),('11 efektsiz',im(11,('efekt',))),('11 yalnız efekt',im(11,only='efekt'))]): put(28+c,q,t)
s.save(out)
