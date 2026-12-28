class_name FiresideRules
extends Resource
## Ateşin başındaki bütün sayılar: demir, ustalık, örs, Damga taşı, ışık. Ev ocağı ve ara ocak aynı dosyayı okur.
## Kararlar: design/oynanis/kararlar.md 13, 15 ve 16. Fiyatlar ve miktarlar oradaki öneriler; denenmedi.

@export_group("Demir")
@export var temp_common_iron: bool = true    ## GEÇİCİ: elit ve boss gelince kapanır. Açıkken sıradan düşman da demir düşürür; kapalıyken yalnız kıvılcım verir
@export var iron_per_enemy: int = 1          ## temp_common_iron açıkken sıradan düşmandan düşen demir
@export var iron_by_group: Dictionary[StringName, int] = {&"elite": 3, &"boss": 12}   ## Bu gruptaki düşman ölünce bıraktığı demir (tasarim.md: elit 3, boss 12)
@export var cache_iron: int = 3              ## Odaya konan demir yığınının (IronCache) verdiği; yığın kendi sayısını taşıyabilir (demir kapısı 3, Sapma 4)
@export var iron_throw: Vector2 = Vector2(70.0, 190.0)   ## Saçılış: yana en çok, yukarı en çok (birim/sn)

@export_group("Ustalık")
@export var mastery_prices: Array[int] = [10, 30, 30, 30, 30]   ## Seviye başına demir; uzunluğu en yüksek seviyedir
@export var open_levels: int = 1             ## Açılan bölgelerin izin verdiği seviye: bölge başına bir; boss yenilince artar
@export var mastery_powers: Array[FightPower] = []   ## Seviye → oyuncunun gücü; ilki ustalıksız
@export var lock_line: String = "Sıradaki için önce Kül Bozkırı'nın ocağını yak."
@export var anvil_strikes: int = 3           ## Örse bu kadar vuruş; sonuncusunda demir gider
@export var anvil_forget: float = 2.0        ## Bu kadar ara verilirse sayım silinir, demir gitmez (sn)

@export_group("Damga")
@export var damgas: Array[Damga] = []        ## Oyundaki bütün Damgalar: kayıttaki kimlik buradan dosyaya çevrilir
@export var start_damgas: Array[Damga] = []  ## Bulma gelene dek baştan eldekiler; ilk açılışta takılıdırlar
@export var stone_rest: float = 0.4          ## Taş bundan sık vuruş saymaz (sn)

@export_group("Yer")
@export var reach_pad: float = 16.0          ## Kılıcın değdiği alan kutudan iki yana bu kadar geniş: vuruş ileri taşısa da üç vuruş değer (birim)
@export var near: float = 24.0               ## Durağa bu kadar yaklaşınca yazısı çıkar (birim)
@export var light_radius: float = 176.0      ## Ateşin ışığı: içi güvenli (birim)
@export var flash_time: float = 0.25         ## Vurulan durağın parlaması (sn)
@export var note_time: float = 1.6           ## "Yazıyorum." gibi kısa sözün ekranda kalışı (sn)
