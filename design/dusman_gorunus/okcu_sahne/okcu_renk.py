# Yeni okçunun (yürüyüş v3) rengi: çelik grisi laciverte çekilir, çıplak el koyu deri eldivene döner. Yalnız renk değişir, çizgi değişmez.
import colorsys
def yesil(r,g,b): return g>r+22 and g>b+22
def boya(im, zemin=None):
    o=im.convert("RGB").copy(); p=o.load(); W,H=o.size
    for y in range(H):
        for x in range(W):
            r,g,b=p[x,y]
            if yesil(r,g,b):
                if zemin: p[x,y]=zemin
                continue
            h,s,v=colorsys.rgb_to_hsv(r/255,g/255,b/255)
            if H*0.50<y<H*0.64 and r>88 and r>g+13 and r>b+20 and (h<0.095 or h>0.96):             # ten: yalnız el hizası
                k=(0.30*r+0.59*g+0.11*b)/255; p[x,y]=(int(20+95*k),int(15+68*k),int(14+52*k))
            elif v>0.47 and r>b+7: pass                                                         # kiriş, ok tüyü, yay sargısı: olduğu gibi
            elif s<0.24 and v>0.10:                                                             # çelik ve gri kumaş
                l=(r+g+b)/3; p[x,y]=(int(l*0.80),int(l*0.93),min(255,int(l*1.14)))
    return o
