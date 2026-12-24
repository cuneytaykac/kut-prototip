# Son karşılaştırma sayfasını kurar: python son_kur.py  -> ../dinle_son.html
import base64, json, os
K = os.path.dirname(os.path.abspath(__file__)); SET = os.path.join(K, '..', 'setler')
T = [(4, '4: seçtiğin gibi', 'Savurma takım 2’den, öteki sesler takım 1’den. Hiç dokunulmadı.'),
     (5, '5: ince ayarlı', 'Aynı sesler. Vuruşlar biraz daha dolgun; ağır vuruş ve yere çakış daha ağır.')]
AD = ['savurma_1', 'savurma_2', 'savurma_3', 'isabet_1', 'isabet_2', 'isabet_3', 'hazirlik', 'inis_1', 'cakis_1']
v = [dict(no=n, ad=a, tarif=t, sesler={x: base64.b64encode(open(f'{SET}/set_{n}/{x}.wav', 'rb').read()).decode() for x in AD}) for n, a, t in T]
h = open(os.path.join(K, 'son.html'), encoding='utf-8').read(); assert h.count('/*VERI*/') == 1
h = h.replace('/*VERI*/', json.dumps(v, ensure_ascii=False)); c = os.path.join(K, '..', 'dinle_son.html')
open(c, 'w', encoding='utf-8', newline='\n').write(h); print(os.path.normpath(c), len(h) // 1024, 'KB')
