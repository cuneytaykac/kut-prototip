# Hareket katmanlarının denetimi: katmanlar birleşince aynı kare mi, kaynakla fark, denetim görseli, önizleme gif'i.
import json,glob,sys,os,subprocess
from multiprocessing import Pool
from PIL import Image,ImageDraw,ImageFont
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from move_layers import sira
M={"idle":("idle_katman2","idle_hd_deneme",(120,25,300,340),0),"run":("run_katman","run_temiz",(50,15,280,335),0),"attack":("attack_katman","attack_hd_deneme",(0,0,435,345),10),"jump":("jump_katman","jump_temiz",(100,15,345,380),15),"fall":("fall_katman","fall_hd_deneme",(45,40,405,345),9),"dash":("dash_katman","dash_kaynak",(60,30,360,340),5),"calm":("calm_katman","calm_kaynak",(145,30,335,340),17)}
def is_(mv):
    D,src,B,orn=M[mv]; J=json.load(open(D+"/kalkan.json")); K=J["kareler"]; S=sorted(glob.glob(src+"/*.png")); z=2; w,h=(B[2]-B[0])*z,(B[3]-B[1])*z; F=ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf",18); n=6 if mv!="attack" else 5; bad=tot=dif=0; T=[]
    def im(i,off=(),only=None):
        q=None
        for t in sira(K[i]):
            L=Image.open(f"{D}/{t}/{i:02d}.png"); q=q or Image.new("RGBA",L.size)
            if t not in off and only in(None,t): q.alpha_composite(L)
        return q
    for i,k in enumerate(K):
        q=im(i); bad+=q.tobytes()!=Image.open(f"{D}/birlikte/{i:02d}.png").tobytes(); T.append((f"{i:02d}  {k['ms']} ms",q)); a=Image.open(S[i]).convert("RGBA").load(); b=q.load(); N=[Image.open(f"{D}/{t}/{i:02d}.png").getchannel("A").load() for t in("kalkan","kilic","kor","yuz","efekt")+(("isik",) if mv=="calm" else ())]   # calm: nabız ışığı kaynakta yok
        for y in range(q.height):
            for x in range(q.width):
                if not b[x,y][3] or any(m[x,y] for m in N): continue
                tot+=1; dif+=not a[x,y][3] or max(abs(a[x,y][c]-b[x,y][c]) for c in range(3))>12
    o=orn
    for t,q in((f"{o:02d} kalkansız",im(o,("kalkan",))),(f"{o:02d} külahsız",im(o,("kulah",))),(f"{o:02d} kuşaksız, kılıçsız",im(o,("kusak","kilic"))),(f"{o:02d} korsuz, elsiz",im(o,("kor","isik","el"))),(f"{o:02d} yalnız kaftan",im(o,only="kaftan")),(f"{o:02d} yalnız kılıç",im(o,only="kilic"))): T.append((t,q))
    s=Image.new("RGB",(n*w,-(-len(T)//n)*(h+26)),(54,66,62)); d=ImageDraw.Draw(s)
    for c,(t,q) in enumerate(T):
        x,y=c%n*w,c//n*(h+26); q=q.crop(B).resize((w,h),0); s.paste(q,(x,y+26),q); d.text((x+8,y+2),t,font=F,fill=(255,230,120))
    s.save(D+"_denetim.png"); subprocess.run([sys.executable,os.path.join(os.path.dirname(__file__),"preview_gif.py"),D+"/birlikte",D+".gif",str(B[0]),str(B[2]),",".join(str(k["ms"]) for k in K)],check=True,stdout=subprocess.DEVNULL)
    return f"{mv}: {len(K)} kare | katman birleşimi farklı kare: {bad} | kaynakla fark %{100*dif/tot:.2f} ({dif}/{tot})"
if __name__=="__main__":
    with Pool(5) as p: print("\n".join(p.map(is_,sys.argv[1:] or list(M))))
