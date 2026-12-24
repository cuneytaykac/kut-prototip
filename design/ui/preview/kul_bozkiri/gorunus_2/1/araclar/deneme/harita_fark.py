import json,sys
def oku(y):
    d=json.load(open(y,encoding="utf-8")); r={}
    for l in d["levels"]:
        for x in l["layerInstances"]:
            for e in x["entityInstances"]: r.setdefault(l["identifier"],[]).append((e["__identifier"],tuple(e["px"]),str([f["__value"] for f in e["fieldInstances"]])))
            if x["intGridCsv"]: r[l["identifier"]+"_csv"]=x["intGridCsv"]
    return r
a,b=oku(sys.argv[1]),oku(sys.argv[2])
for k in a:
    if k.endswith("_csv"): print(k,"ayni" if a[k]==b[k] else "FARKLI")
    else: print(k,"\n  yalniz 1:",sorted(set(a[k])-set(b[k])),"\n  yalniz 2:",sorted(set(b[k])-set(a[k])))
