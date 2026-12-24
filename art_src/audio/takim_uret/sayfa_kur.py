# Dinleme sayfasını kurar: python sayfa_kur.py  -> ../dinle_takim.html
import base64, json, os
K = os.path.dirname(os.path.abspath(__file__)); SET = os.path.join(K, '..', 'setler')
T = [(1, 'Takım 1: Örs', 'Her vuruş örse inen çekiç gibi: temiz, tiz ve kısa bir çınlama.', 'Savurma: yalnız hava. Yumuşak girer, açılır, söner.'),
     (2, 'Takım 2: Kül ve kor', 'Kılıç kömürleşmiş bir gövdeyi yarar: tok ve kuru, ardından kül dökülür; çınlama yok.', 'Savurma: hava ve altında kalın bir gövde.'),
     (3, 'Takım 3: Eski demir', 'Paslı, kalın demir: boğuk vurur, gevşek parçası bir daha çarpar ve sürter.', 'Savurma: hava, sonunda çok kısık bir demir tınısı.'),
     (0, 'İlk tur', 'Beğenmediğin seslerden kurulu, yalnız karşılaştırmak için.', 'Savurma: eski hâli.')]
AD = ['savurma_1', 'savurma_2', 'savurma_3', 'isabet_1', 'isabet_2', 'isabet_3', 'hazirlik', 'inis_1', 'inis_2', 'cakis_1', 'cakis_2']
v = [dict(no=n, ad=a, tarif=t, savurma=s, sesler={x: base64.b64encode(open(f'{SET}/set_{n}/{x}.wav', 'rb').read()).decode() for x in AD}) for n, a, t, s in T]
h = open(os.path.join(K, 'sayfa.html'), encoding='utf-8').read(); assert h.count('/*VERI*/') == 1
h = h.replace('/*VERI*/', json.dumps(v, ensure_ascii=False)); c = os.path.join(K, '..', 'dinle_takim.html')
open(c, 'w', encoding='utf-8', newline='\n').write(h); print(os.path.normpath(c), len(h) // 1024, 'KB')
