# ova boyacısının yeni renkleri: ışıkta altın ot ve açık kül. Gölge ve huzme karede eklenir
s = open("eski/ova.js", encoding="utf-8").read()
s = s.replace("R=require(`./renk_${no}.js`),C=R.ova,CIK=`${__dirname}/../${no}/steppe/`", "C=require('./ova_renk.js'),CIK=`${__dirname}/../katman/`")
i = s.index("if(!ne||ne==='tepe')"); s = s[:i]
open("ova.js", "w", encoding="utf-8").write(s)
