class_name SwordSoundRules
extends Resource
## Kılıç seslerinin denemesindeki sayılar (data/trial/sword_sounds.tres)

@export var volume_db: float = 0.0           ## Bütün kılıç sesleri; sesler arası denge dosyaların kendisindedir
@export var pitch_spread: float = 0.05       ## Her çalışta perde en çok bu oranda oynar
@export var hit_pitch_spread: float = 0.015  ## İsabette daha az: büyük oynama örs çınlamasını ezgi gibi duyurur
@export var hit_under_landing_db: float = -6.0   ## İsabet, ağır vuruşun inişine ya da çakışa binince: toplam ses tavanını aşmasın
@export var volume_spread: float = 1.0       ## Her çalışta gürlük en çok bu kadar oynar (dB)
@export var swing_delays: PackedFloat32Array = [0.0, 0.0, 0.033]   ## Kombonun her vuruşunda savurma ne kadar geç başlar (sn): 3. vuruş 90 ms'de değer, sesi 50-60 ms'de en gür
@export_group("Hazırlık")
@export var charge_fade_in: float = 0.12     ## Yumuşak girer: tuşu bir an geç bırakan komboda duyulmasın
@export var charge_fade_out: float = 0.06    ## Hazırlık bozulunca
