"""Koşu 4'ün 38 karesini 13 katmana ayırır. Kurallar demirci_kosu3_katman ile aynı; eklemler yeni mankenden (kollar + omuz), kının ucu yeni videodan ölçüldü. Katmanlar üst üste gelince kare birebir aynıdır; denetlenir.

Çıktı: demirci_kosu4_katman/<katman>/NN.png, birlikte/, klip.json, demirci_kosu4_etiket.png (denetim resmi). Tek işlemle çalışır.
Çalıştır (anim klasöründe):  python -B tools/demirci_kosu4_katman.py [etiket: yalnız denetim resmi] [kare numaraları] [xN: büyütme] [çıktı.png]
"""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import demirci_kosu4_manken as Y
import demirci_kosu3_katman as K
from demirci_kosu4_kare import A, TUR
Y.M.kosu = Y.kosu_omuz                                          # videonun izlediği hedef: kollar + omuz ve göğüs
K.KARE, K.D, K.TUR = f"{A}/demirci_kosu4_kare", f"{A}/demirci_kosu4_katman", TUR; K.KLIP = json.load(open(f"{K.KARE}/klip.json")); SIRA, KOK = K.SIRA, K.KOK
K.UC = [(-80, 44), (-81, 43), (-83, 41), (-83, 38), (-86, 30), (-88, 23), (-89, 16), (-90, 11), (-88, 5), (-86, -1), (-85, -1), (-83, 2), (-83, 7), (-83, 15), (-82, 23), (-81, 31), (-80, 39), (-79, 43), (-78, 45), (-78, 46),
        (-79, 44), (-81, 43), (-83, 39), (-84, 33), (-86, 26), (-88, 19), (-89, 12), (-89, 5), (-88, 0), (-85, 0), (-84, 2), (-83, 4), (-83, 11), (-82, 19), (-81, 29), (-80, 36), (-79, 41), (-79, 43)]     # kının ucu, kalçaya göre
K.ETEK = {}
eklem, topuzlar, etiket_resmi = K.eklem, K.topuzlar, K.etiket_resmi; sm, kr, N8 = K.sm, K.kr, K.N8

# Gözle bulunan yerler: kollar bu koşuda gövdenin önünden ve arkasından çok daha geniş geçiyor. Yalnız etiket değişir, kare değişmez.
oran = lambda c: c[0] / max(1, c[1])
RENKLER = {"hepsi": lambda c: True, "kirmizi": lambda c: c[0] >= 58 and oran(c) >= 2.2, "gri": lambda c: kr(c) < .2, "pan": lambda c: 26 <= c[0] <= 48 and 1.2 <= oran(c) <= 1.65, "koyu": lambda c: c[0] < 62, "gumus": lambda c: kr(c) < .15 and sm(c) > 330,
           "kahve": lambda c: kr(c) >= .2, "isik": lambda c: c[0] > 130 and c[0] > 1.35 * c[1], "yaka": lambda c: 62 <= c[0] < 175, "acik": lambda c: c[0] > 120, "kizgin": lambda c: c[0] > 85, "bez": lambda c: oran(c) < 1.55, "kin": lambda c: c[0] <= 80 and kr(c) >= .24 and oran(c) < 2.15, "golge": lambda c: c[0] < 62 and oran(c) < 2.15}
KOL_ = ("kol", "uzak_kol"); GOV = ("kin", "gomlek", "kusak", "uzak_kol", "kol", "onluk")
KINB = ([(98, 195), (120, 195), (120, 214), (98, 214)], ("kusak", "gomlek"), "kin", "kin")      # kının gömlek eteği ile kuşağın ucu arasında kalan şeridi
YER = {                                                         # kare: [(çokgen, hangi etiketlerden, hangi etikete, renk)]
    36: [([(162, 162), (174, 162), (174, 167), (162, 166)], ("onluk",), "kusak", "acik")],
    5: [([(121, 151), (129, 147), (129, 158), (125, 162), (123, 168), (119, 168)], ("gomlek",), "uzak_kol", "koyu")],
    6: [([(122, 147), (129, 147), (129, 161), (122, 161)], ("gomlek",), "uzak_kol", "acik"), ([(121, 158), (131, 160), (127, 163), (125, 169), (121, 169)], ("gomlek",), "uzak_kol", "koyu"), ([(181, 124), (189, 124), (190, 134), (185, 135), (184, 131), (181, 130)], ("kol",), "kor", "kizgin"), ([(153, 89), (170, 91), (179, 98), (179, 102), (168, 102), (153, 99)], ("bas",), "gomlek", "yaka"), ([(168, 96), (180, 96), (180, 111), (177, 111), (170, 102)], ("kol",), "gomlek", "hepsi")],
    7: [([(155, 92), (168, 93), (171, 98), (165, 101), (155, 101)], ("bas",), "gomlek", "yaka")],
    8: [([(168, 176), (175, 176), (175, 182), (168, 182)], ("onluk",), "uzak_kol", "hepsi"), ([(156, 95), (168, 95), (171, 99), (162, 103), (156, 103)], ("bas",), "gomlek", "yaka"), ([(154, 99), (163, 99), (163, 103), (154, 103)], ("bas",), "gomlek", "hepsi"), ([(167, 177), (177, 181), (187, 184), (187, 188), (171, 189), (167, 187)], ("onluk", "kilic", "kol"), "uzak_kol", "kahve"), ([(107, 186), (116, 186), (116, 197), (107, 197)], ("kin",), "gomlek", "hepsi"), ([(172, 145), (184, 145), (184, 157), (172, 157)], ("kol",), "onluk", "hepsi")],
    9: [([(154, 182), (160, 182), (160, 185), (154, 185)], ("kusak",), "kol", "gri"), ([(131, 136), (142, 136), (142, 152), (131, 152)], ("gomlek",), "kol", "hepsi"), ([(159, 95), (167, 95), (168, 99), (160, 102)], ("bas",), "gomlek", "yaka"), ([(164, 155), (180, 155), (181, 162), (176, 172), (172, 170), (166, 161)], ("kol",), "onluk", "gri"), ([(174, 161), (205, 158), (205, 178), (188, 178), (181, 177), (174, 170)], ("kol",), "uzak_kol", "hepsi"), ([(106, 184), (119, 184), (119, 197), (110, 197)], ("kin",), "gomlek", "hepsi"), ([(105, 199), (122, 199), (122, 212), (105, 212)], ("gomlek",), "kin", "hepsi")],
    10: [([(181, 149), (188, 149), (188, 158), (181, 158)], ("gomlek",), "uzak_kol", "hepsi"), ([(161, 95), (166, 95), (166, 100), (161, 101)], ("bas",), "gomlek", "yaka"), ([(162, 175), (169, 175), (169, 181), (162, 181)], ("kol",), "kusak", "isik"), ([(156, 160), (180, 160), (172, 172), (170, 178), (166, 175), (160, 167)], ("kol",), "onluk", "gri"), ([(169, 180), (177, 180), (177, 184), (169, 184)], ("kol", "uzak_kol"), "kilic", "gri"), ([(181, 191), (187, 191), (187, 198), (184, 198)], ("kol",), "kilic", "koyu"),
         ([(105, 200), (122, 200), (122, 212), (105, 212)], ("gomlek", "kusak"), "kin", "koyu")],
    11: [([(148, 148), (149, 148), (149, 162), (143, 162), (143, 158), (144, 155), (146, 152)], ("kol",), "gomlek", "hepsi"), ([(144, 163), (150, 163), (150, 171), (145, 171)], ("kol",), "onluk", "hepsi"), ([(146, 172), (153, 172), (153, 180), (147, 180)], ("kol",), "kusak", "hepsi"), ([(110, 193), (117, 193), (117, 200), (110, 200)], ("kin",), "gomlek", "hepsi"), ([(105, 201), (124, 201), (124, 213), (105, 213)], ("gomlek", "kusak"), "kin", "koyu"), ([(140, 170), (153, 170), (153, 187), (143, 187)], ("kol",), "kusak", "kirmizi"), ([(143, 163), (160, 163), (160, 174), (146, 172)], ("kol",), "onluk", "gri"), ([(166, 182), (173, 182), (173, 193), (166, 193)], ("kol",), "kilic", "hepsi")],
    12: [([(133, 151), (139, 151), (139, 158), (134, 158)], ("kol",), "gomlek", "hepsi"), ([(133, 179), (145, 179), (145, 188), (133, 188)], ("kol",), "onluk", "gri"), ([(131, 163), (140, 163), (140, 178), (131, 178)], ("kol",), "kusak", "kirmizi")],
    13: [([(127, 173), (135, 173), (136, 182), (135, 195), (131, 186), (127, 183)], ("kol", "onluk"), "gomlek", "kahve"), ([(105, 204), (125, 204), (125, 217), (105, 217)], ("kol",), "kin", "hepsi"), ([(125, 196), (142, 196), (142, 214), (125, 214)], ("kol",), "pantolon", "pan"), ([(125, 204), (132, 204), (132, 214), (125, 214)], ("kol",), "pantolon", "golge")],
    14: [([(112, 193), (123, 193), (123, 201), (112, 201)], ("kin",), "gomlek", "koyu")],
    15: [([(152, 203), (166, 203), (166, 218), (152, 218)], ("onluk",), "pantolon", "pan")], 17: [([(155, 197), (168, 197), (168, 213), (155, 213)], ("onluk",), "pantolon", "pan")],
    22: [([(156, 160), (171, 160), (171, 168), (156, 168)], ("onluk",), "kusak", "acik")],
    23: [([(117, 191), (130, 190), (134, 185), (134, 192), (122, 200), (117, 197)], ("kol",), "pantolon", "golge")],
    24: [([(129, 156), (138, 158), (141, 162), (131, 161)], ("kol",), "gomlek", "hepsi"), ([(127, 148), (131, 148), (131, 157), (128, 157)], ("kol",), "gomlek", "hepsi"), ([(135, 182), (147, 182), (147, 190), (142, 195), (135, 195)], ("kusak",), "kol", "hepsi"), ([(147, 178), (153, 178), (153, 192), (147, 194)], ("kol",), "kusak", "kirmizi"), ([(121, 186), (131, 186), (131, 194), (127, 199), (121, 199)], ("kin", "kol"), "pantolon", "golge")],
    25: [([(137, 149), (141, 149), (141, 158), (138, 158)], ("kol",), "gomlek", "hepsi"), ([(165, 179), (171, 179), (171, 185), (165, 185)], ("kol",), "kilic", "gumus"), ([(141, 155), (176, 155), (170, 170), (157, 170), (151, 168), (147, 164)], ("kol",), "onluk", "gri"), ([(118, 170), (128, 170), (128, 182), (118, 182)], ("onluk",), "gomlek", "hepsi")],
    26: [([(150, 150), (182, 150), (176, 162), (172, 168), (169, 170), (164, 168), (157, 161), (151, 156)], ("kol",), "onluk", "gri"), ([(181, 184), (187, 184), (187, 193), (178, 194)], ("kol",), "kilic", "gri"), ([(122, 191), (134, 189), (129, 199), (122, 200)], ("kin",), "pantolon", "golge")],
    27: [([(143, 176), (150, 180), (150, 184), (143, 181)], ("kol",), "kusak", "hepsi"), ([(155, 150), (184, 150), (181, 158), (178, 167), (170, 166), (160, 161)], ("kol",), "onluk", "gri"), ([(186, 185), (191, 185), (191, 189), (186, 189)], ("kol",), "kilic", "hepsi"), ([(172, 183), (187, 184), (186, 190), (173, 190)], ("onluk", "kilic", "kol"), "uzak_kol", "kahve"), ([(177, 180), (187, 180), (187, 184), (177, 184)], ("kilic",), "kol", "hepsi"), KINB],
    28: [KINB, ([(171, 145), (186, 145), (186, 157), (171, 157)], ("kol", "gomlek"), "onluk", "hepsi")], 30: [([(183, 120), (189, 120), (189, 132), (183, 132)], ("kol", "onluk"), "gomlek", "hepsi"), KINB, ([(185, 128), (198, 128), (198, 142), (185, 142)], ("gomlek",), "kor", "kizgin")],
    29: [KINB, ([(167, 181), (181, 181), (181, 187), (167, 187)], ("kol",), "uzak_kol", "hepsi"), ([(175, 198), (180, 198), (180, 204), (175, 204)], ("kilic", "onluk"), "uzak_kol", "acik")],
    31: [([(125, 157), (138, 160), (138, 164), (133, 166), (131, 170), (130, 178), (124, 178)], ("gomlek",), "uzak_kol", "koyu"), ([(133, 148), (138, 148), (138, 157), (133, 157)], ("gomlek",), "uzak_kol", "acik"), KINB, ([(189, 126), (193, 126), (197, 130), (197, 137), (194, 139), (191, 138), (191, 133), (189, 129)], ("kol",), "kor", "kizgin")],
    32: [([(104, 200), (124, 200), (124, 214), (104, 214)], ("uzak_kol",), "kin", "hepsi"), ([(122, 199), (135, 197), (132, 207), (122, 209)], ("uzak_kol",), "pantolon", "golge")],
    33: [([(169, 169), (175, 169), (175, 174), (169, 174)], ("onluk",), "kusak", "acik"), ([(172, 179), (177, 179), (177, 184), (172, 184)], ("kusak",), "kilic", "gri"), ([(124, 170), (133, 170), (133, 180), (124, 180)], ("onluk",), "gomlek", "hepsi")]}
BACAK = {                                                       # diz ile çizmenin karıştığı yerler
    10: [([(147, 275), (158, 271), (175, 267), (175, 275), (158, 287), (149, 284)], ("cizme",), "pantolon", "bez")], 12: [([(126, 255), (153, 255), (153, 263), (147, 268), (142, 276), (138, 285), (126, 285)], ("cizme",), "pantolon", "hepsi")],
    28: [([(151, 262), (163, 262), (163, 271), (151, 271)], ("cizme",), "pantolon", "hepsi"), ([(136, 262), (146, 262), (144, 272), (136, 272)], ("pantolon",), "cizme", "hepsi")],
    29: [([(119, 254), (137, 254), (133, 262), (131, 272), (119, 272)], ("pantolon",), "cizme", "hepsi"), ([(159, 253), (166, 253), (166, 262), (159, 262)], ("cizme",), "pantolon", "hepsi")],
    30: [([(164, 262), (177, 262), (177, 276), (163, 276)], ("pantolon",), "cizme", "hepsi"), ([(153, 278), (159, 276), (159, 290), (146, 290), (146, 284)], ("pantolon",), "cizme", "hepsi")], 31: [([(157, 262), (165, 262), (165, 282), (148, 282), (152, 272)], ("pantolon",), "cizme", "hepsi")]}
PANT = dict.fromkeys((4, 5, 6, 7, 8, 9, 10, 21, 22, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33), 120) | {11: 125, 14: 123, 23: 121}          # kın bacağın ardına bu sütunda girer; sağındaki koyu yer pantolon


# Önlüğün omuz askısı: kaynakta kahveye yakın gri şerit. Bu koşuda sırt daha çok döndüğü için arkadan da görünüyor (yakın ve uzak askı kürekte birleşir). Orta çizgisi kare kare gözle okundu; bandın içindeki koyu ve gri pikseller önlüğün.
ASKI = {0: [(171, 92.5), (164, 92.8), (157.5, 95), (151, 99), (146, 104), (142, 109.5), (139, 114.5), (137, 119)], 1: [(169, 92.5), (160, 93), (155, 96), (150, 100), (145.6, 104.2), (141.9, 108.6), (138.7, 113.6), (136.8, 118)],
        2: [(168.2, 92.8), (161.4, 91.8), (155.7, 94.3), (150.7, 97.5), (145.7, 102.4), (142, 107.4), (138.9, 113), (136.4, 118)], 3: [(169, 93.6), (161.5, 92.4), (156.5, 94.3), (151.5, 97.4), (146.5, 101.8), (142.1, 106.8), (138.4, 112.4), (135.9, 118)],
        4: [(166, 93.6), (158.5, 93), (152.2, 95.5), (147.2, 98.6), (142.2, 103.6), (138.5, 109.2), (135.4, 115.5), (134.1, 120.5)], 5: [(162, 96.6), (155.5, 96.6), (150.5, 99.1), (145.5, 103.5), (141, 108.5), (138, 114.8)],
        6: [(166, 99), (160, 98.6), (153.8, 99.7), (148.8, 103), (144.4, 108), (140.6, 114)], 7: [(152, 103), (155.8, 101.6), (161, 100.6), (167, 101.8), (170.8, 104.2), (174.5, 109), (176.4, 114.8), (177, 122), (177.6, 132)],
        8: [(156.5, 101.6), (161.5, 101.6), (167.8, 104), (171.5, 108.5), (173.8, 116), (174.6, 124.8), (174.2, 132), (173.4, 139.8), (173.4, 144.8)], 9: [(157.2, 102.2), (162.2, 102.9), (167.2, 105.4), (171, 110.4), (173.5, 117.2), (174.1, 124.8), (173.9, 132), (173.1, 138.5), (172.6, 144.8)],
        10: [(158, 103), (164.2, 104.9), (169.2, 110.5), (172.4, 116.8), (173.2, 123), (173.2, 130.5), (172.4, 138), (171.8, 144.2)], 11: [(160, 102.4), (165, 105.5), (168.8, 110.5), (171.2, 116.8), (171.6, 124.2), (171.2, 131.8), (170.6, 140.5), (170.2, 144.2)],
        12: [(162, 101.8), (165.8, 105.5), (169.5, 111.8), (171.7, 119.2), (171.7, 128), (171.1, 136.8), (170.7, 142.4)], 13: [(163.4, 98.6), (167.1, 101.8), (170.9, 107.4), (172.7, 114.2), (173.1, 121.8), (172.7, 130.5), (172.4, 139.2)],
        14: [(162.9, 97.4), (167.2, 101.8), (171, 108), (172.5, 115.5), (172.6, 124.2), (172.2, 133), (172, 138.6)], 15: [(162.4, 94.8), (165.5, 98.5), (168.6, 104.8), (170.5, 111), (171.1, 118.5), (170.9, 127.2), (170.7, 135.4)],
        16: [(161.9, 92.9), (165.6, 97.9), (168.7, 104.8), (169.6, 112.2), (170, 119.8), (169.7, 127.2), (169.5, 132.9)], 17: [(160.1, 90.4), (163.9, 95.4), (167, 102.2), (168.2, 109.8), (168.4, 118.5), (168.2, 130.4)],
        18: [(158.4, 89.1), (162.1, 94.1), (165.2, 101), (166.7, 108.5), (166.9, 117.2), (166.7, 129.8)], 19: [(156.6, 88.5), (160.4, 92.9), (163.5, 99.1), (165.4, 106.6), (165.7, 116), (165.6, 129.1)],
        20: [(154.9, 89.2), (158.6, 94.2), (161.7, 100.5), (163.9, 108), (164.5, 116.8), (164.9, 128.6)], 21: [(154.4, 89.2), (158.1, 94.2), (161.2, 100.5), (163.1, 108), (163.7, 116.8), (163.7, 128)],
        22: [(153.9, 90.5), (157.6, 95.5), (161, 101.8), (162.9, 109.2), (163.4, 118), (163.5, 131.1)], 23: [(154, 93), (157.7, 97.4), (160.9, 103), (163, 110.5), (163.7, 119.2), (163.6, 133.6)],
        24: [(156, 96.8), (159.7, 100.5), (162.9, 106.1), (165, 113.6), (165.5, 123), (165.4, 136.1)], 25: [(156.1, 99.1), (161.1, 102.9), (164.9, 108.5), (167.4, 115.4), (167.7, 124.8), (167.5, 138.5)],
        26: [(157.5, 101), (163.1, 104.1), (167.5, 109.8), (170, 116.6), (170.9, 124.8), (170, 133.5), (169.4, 141)], 27: [(155.7, 104.8), (160.7, 104.1), (167, 107.9), (171.4, 114.8), (173, 122.9), (172.6, 131), (171.4, 139.8), (170.7, 142.9)],
        28: [(154, 108.5), (159, 106.6), (165.2, 107.2), (170.9, 111), (174.6, 117.2), (175.9, 124.8), (175, 132), (174, 139.8), (173.4, 145.4)], 29: [(153.5, 109.7), (159.7, 107.5), (166, 107.9), (171.6, 111), (176, 117.2), (178.1, 124.8), (177.9, 133.5), (177.5, 143.5)],
        30: [(149.9, 111.8), (154.2, 108), (160.5, 107.1), (166.7, 107.4), (171.7, 108.6), (176.7, 111.8), (180.5, 116.8), (182, 124.2), (182.6, 131)], 31: [(145, 121.8), (148.7, 115.5), (153.7, 111.1), (160, 108), (167.5, 106.8), (173.7, 108), (180, 111.1)],
        32: [(143.2, 125.5), (146.4, 118), (150.7, 112.4), (156.4, 108), (163.2, 104.9), (170.7, 104.2), (177, 105.5), (182, 108)], 33: [(143.4, 128), (145.2, 121.8), (149, 115.5), (152.7, 111.1), (157.7, 106.8), (164, 103.6), (171.5, 101.8), (179, 102.4)],
        34: [(142.2, 126.8), (144.7, 119.2), (147.9, 114.2), (152.2, 108.6), (158.5, 104.2), (166, 101.1), (173.5, 100.5), (181, 101.8)], 35: [(141.7, 122.2), (144.2, 116), (147.4, 110.4), (151.7, 105.4), (158, 101), (165.5, 98.2), (173, 97.5), (180.5, 99.1)],
        36: [(141.2, 119.8), (143.1, 114.1), (146.9, 108.5), (151.2, 104.1), (157.5, 99.8), (165, 96.2), (172.5, 95.4), (178.7, 97.2)], 37: [(140.1, 117.2), (142.6, 111.6), (146.4, 106.6), (150.7, 102.2), (157, 97.9), (163.9, 94.5), (170.7, 93.8), (178.2, 95.4)]}
ASKI2 = {0: [(149.5, 89.5), (146, 94), (143.5, 98.5), (141.5, 103), (139.5, 108)], 1: [(147.5, 90.5), (145, 94.2), (142.9, 98.6), (141.2, 103.6), (139.4, 108.6)], 2: [(146.4, 91.8), (143.2, 96.1), (140.7, 101.1), (138.9, 106.8), (137.6, 111.8)], 3: [(145.2, 94.2), (142.1, 98.6), (139.6, 103.6), (137.1, 109.2)],
         4: [(144.1, 98), (141, 101.8), (138.5, 106.1)], 31: [(153.7, 104.9), (150.6, 109.2), (148.7, 113)], 32: [(153.2, 103), (150.7, 107.4), (148.2, 112.4), (146.4, 116.8)], 33: [(155.2, 99.9), (152.7, 103.6), (150.2, 108.6), (147.7, 113.6)], 34: [(152.2, 98.6), (149.7, 103), (147.9, 107.4), (145.4, 113)],
         35: [(151.1, 95.4), (149.2, 99.8), (146.7, 104.8), (144.9, 109.8), (143, 115.4)], 36: [(150.6, 93.5), (148.1, 97.9), (145.6, 102.9), (143.1, 108.5), (141.2, 114.1)], 37: [(148.9, 91.6), (146.4, 96), (143.9, 101), (141.4, 107.2), (139.5, 112.9)]}


def cizgiye(p, q):                                              # noktanın kırık çizgiye uzaklığı
    e = 99
    for a, b in zip(q, q[1:]):
        dx, dy = b[0] - a[0], b[1] - a[1]; u = max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (dx * dx + dy * dy))); e = min(e, math.hypot(p[0] - a[0] - u * dx, p[1] - a[1] - u * dy))
    return e


def aski(i, P, L):
    on = 8 <= i <= 29; q, r = ASKI[i], ASKI2.get(i)             # önden görünen askının ortası ışıkta açık gri; arkadan ve incelince yalnız koyu
    x0, x1, y0, y1 = min(x for x, _ in q) - 14, max(x for x, _ in q) + 9, min(y for _, y in q) - 8, max(y for _, y in q) - (0 if on else -5); alan = [n for n in P if x0 < n[0] < x1 and y0 < n[1] < y1 and L[n] in ("gomlek", "kol", "uzak_kol", "onluk")]; ONCE = {}
    for n in alan:
        c = P[n]; u = cizgiye(n, q); v = cizgiye(n, r) if r else 99
        if (u <= 3.7 or v <= 2.5) and c[0] <= 62 or on and u <= 2.7 and kr(c) <= .26 and c[0] <= 125: L[n] = "onluk"
        elif L[n] == "onluk" and u < 14: ONCE[n] = 1            # askının çevresinde gri çıkmış kumaş önlük sanılmış
    for _ in range(12):
        for n in sorted(ONCE):
            v = [L.get((n[0] + a, n[1] + e)) for a, e in N8 if (n[0] + a, n[1] + e) not in ONCE]; v = [t for t in v if t in ("gomlek", "kol", "uzak_kol")]
            if v: L[n] = max(sorted(set(v)), key=v.count); del ONCE[n]
    for n in alan:                                              # bandın içinde kalmış tek tük piksel
        if L[n] != "onluk" and P[n][0] <= 90 and cizgiye(n, q) <= 2.7 and sum(L.get((n[0] + a, n[1] + e)) == "onluk" for a, e in N8) >= 5: L[n] = "onluk"


def boyun(P, L, J):                                             # boynun koyu yanı gömleğe yazılmış: boyundan başlar, yakanın koyu çizgisini geçmez
    b = J["bas"]; q = [n for n, t in L.items() if t == "bas" and P[n][0] >= 150 and b[1] + 8 < n[1] < b[1] + 44 and n[0] < b[0] + 26]
    for x, y in q:
        for a, e in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + a, y + e)
            if n in P and L[n] == "gomlek" and P[n][0] >= 150 and n[1] < b[1] + 42: L[n] = "bas"; q.append(n)
    for _ in range(2):                                          # boynun kenarında kalan açık piksel
        for n in [n for n, t in L.items() if t == "gomlek" and P[n][0] >= 95 and b[1] + 8 < n[1] < b[1] + 40]:
            if sum(L.get((n[0] + a, n[1] + e)) == "bas" and P[(n[0] + a, n[1] + e)][0] >= 95 for a, e in N8) >= 4: L[n] = "bas"


def uc(P, L, J):                                               # kuşak ucunun kenarındaki karışık açık piksel pantolon sanılmış
    for _ in range(2):
        for n in [n for n, t in L.items() if t in ("pantolon", "cizme") and P[n][0] >= 62 and oran(P[n]) >= 1.45 and n[1] < J["kalca"][1] + 70]:
            if sum(L.get((n[0] + a, n[1] + e)) == "kusak" for a, e in N8) >= 2: L[n] = "kusak"


def hale(i, P, L, kor):                                         # korun gövdenin dışına taşan halesi: kor katmanında kalır, boyanmaz
    if not kor or i not in (7, 8, 9, 10, 27, 28, 29, 30): return
    x, y = kor[0], kor[1]
    for n, c in P.items():
        if L[n] in ("gomlek", "uzak_kol") and c[0] > 60 and math.hypot(n[0] - x, n[1] - y) <= 9 and n[0] > x + 1 and any((n[0] + k, n[1]) not in P for k in range(1, 7)): L[n] = "kor"


def duzelt(i, P, L, J):
    h = J["kalca"]; top = h[1] + TOPUZ[i]
    def boya(q, kim, neye, f):
        for n in q:
            if n in P and L[n] in kim and f(P[n]): L[n] = neye
    for q, kim, neye, r in YER.get(i, []) + BACAK.get(i, []): boya(K.O.poly(q), kim, neye, RENKLER[r])
    # kuşağın koyu köşesi gömlek, önlük ya da pantolon sanılmış: kuşaktan başlayıp aynı kırmızıda yürür
    q = [n for n, t in L.items() if t == "kusak"]
    for x, y in q:
        for a, e in N8:
            n = (x + a, y + e)
            if n in P and L[n] in ("gomlek", "onluk", "pantolon", "kin") and RENKLER["kirmizi"](P[n]) and h[1] - 34 < n[1]: L[n] = "kusak"; q.append(n)
    # kının bacağın ardına girdiği yerin sağı: gömleğin eteği, önlüğün yanı ve kuşağın ucu arasındaki koyu yer pantolonun
    if i in PANT:
        k = {(x, y) for x in range(PANT[i], round(h[0]) + 6) for y in range(round(h[1]) + 2, round(h[1]) + 46)}; td = RENKLER["pan"]
        t = {n for n in k if n in P and td(P[n]) and L[n] in GOV and (L[n] not in KOL_ or n[1] > h[1] + 14 or L[n] == "uzak_kol")}; kalan = set(t); ob = []
        while kalan:
            g = [kalan.pop()]
            for x, y in g:
                for a, e in N8:
                    if (x + a, y + e) in kalan: kalan.remove((x + a, y + e)); g.append((x + a, y + e))
            ob.append(g)
        for g in ob:
            if len(g) >= 12: L.update(dict.fromkeys(g, "pantolon"))
        for _ in range(4):                                      # aradaki koyu çizgiler ve tek tük pikseller
            for n in sorted(k):
                if n in P and L[n] in ("kin", "uzak_kol", "kusak", "kol") and P[n][0] < 62 and not RENKLER["kirmizi"](P[n]):
                    v = [L.get((n[0] + a, n[1] + e)) for a, e in N8]
                    if v.count("pantolon") >= 4: L[n] = "pantolon"
    # balçağın gümüşü önlüğe ya da kola yazılmış
    boya({(x, y) for x in range(round(h[0]) + 16, round(h[0]) + 27) for y in range(round(top) - 5, round(top) + 16)}, ("onluk", "kol", "uzak_kol"), "kilic", RENKLER["gumus"])
    # yakanın çizgisi: yakaya değen, saça değmeyen koyu piksel gömleğin
    b = J["bas"]
    for n in [n for n, t in L.items() if t == "bas" and P[n][0] < 62 and b[1] + 14 < n[1] < b[1] + 34]:
        v = [L.get((n[0] + a, n[1] + e)) for a, e in N8]; sac = sum(1 for a, e in N8 if L.get((n[0] + a, n[1] + e)) == "bas" and P[(n[0] + a, n[1] + e)][0] < 62)
        if v.count("gomlek") >= 3 and sac <= 3: L[n] = "gomlek"


_onar = K.onar; TOPUZ = topuzlar()
def onar(i, P, L, J): _onar(i, P, L, J); duzelt(i, P, L, J); aski(i, P, L); boyun(P, L, J); uc(P, L, J); hale(i, P, L, K.bul_kor(P, J))
K.onar = onar; kare = K.kare

if __name__ == "__main__":
    sec = [int(a) for a in sys.argv[1:] if a.isdigit()]; T = topuzlar(); print("topuz (kalçaya göre)", [round(t, 1) for t in T]); R = {}
    for i in sec or range(len(TUR)): R[i] = kare(i, T[i]); print(i, "kor", R[i][2] and tuple(round(v, 1) for v in R[i][2]), {t: sum(1 for e in R[i][1].values() if e == t) for t in SIRA if t not in ("yuz", "namlu")}, flush=True)
    if sec: etiket_resmi(R, sec, next((a for a in sys.argv if a.endswith(".png")), f"{A}/demirci_kosu4_etiket_sinama.png"), next((int(a[1:]) for a in sys.argv if a[0] == "x" and a[1:].isdigit()), 2), 6); sys.exit()
    etiket_resmi(R, list(R), f"{A}/demirci_kosu4_etiket.png")
    if "etiket" in sys.argv: sys.exit()
    for i in R:
        for t, j in R[i][0].items(): os.makedirs(f"{K.D}/{t}", exist_ok=True); j.save(f"{K.D}/{t}/{i:02d}.png")
    json.dump({"sira": SIRA, "video": "demirci_kosu4_v1.mp4", "video_kareleri": TUR, "dizi": list(range(len(TUR))), "ms": [17] * len(TUR), "referans_hiz": 127.45, "birim_kare_basina": round(130 / 60, 4), "ayak": KOK, "kay": [k["kay"] for k in K.KLIP], "kor": [R[i][2] and [round(v, 1) for v in R[i][2]] for i in R],
               "not": "yola bağlı oynatılır: gövde 2,1667 birim gidince bir çizim ilerler. Kor yakın kolun arkasındaysa kor: null"}, open(f"{K.D}/klip.json", "w", encoding="utf-8"), indent=1, ensure_ascii=False); print(K.D)
