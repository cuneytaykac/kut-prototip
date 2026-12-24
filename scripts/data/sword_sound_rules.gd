class_name SwordSoundRules
extends Resource
## Çırağın dövüş ve adım sesleri, sayıları (data/player_sword_sounds.tres)

@export_group("Sesler")
@export var swings: Array[AudioStream] = []      ## Sırası kombonunki: 1., 2., 3. vuruş. Havada rastgele
@export var hits: Array[AudioStream] = []
@export var charges: Array[AudioStream] = []     ## Ağır vuruşun hazırlığı
@export var landings: Array[AudioStream] = []    ## Ağır vuruşta kılıcın yere değişi
@export var slams: Array[AudioStream] = []       ## Aşağı vuruşun yere çarpışı
@export var finishes: Array[AudioStream] = []    ## Kombonun son vuruşu, isabetin yerine
@export var kills: Array[AudioStream] = []       ## Öldüren vuruş, isabetin yerine
@export var dashes: Array[AudioStream] = []
@export var bones: Array[AudioStream] = []       ## Vurulan Körmös'ün karşılığı, isabetin altında
@export var hides: Array[AudioStream] = []       ## Vurulan domuzunki
@export var held: Array[AudioStream] = []        ## Kalkmış baltayı durdurmayan vuruş, isabetin yerine
@export var leaps: Array[AudioStream] = []       ## Taştan, ağaçtan, yaydan kopuş
@export var steps: Array[AudioStream] = []       ## Koşu adımı: 1. ve 3. bir ayağın, 2. ve 4. ötekinin
@export_group("Sayılar")
@export var volume_db: float = 0.0           ## Bütün kılıç sesleri; sesler arası denge dosyaların kendisindedir
@export var pitch_spread: float = 0.05       ## Her çalışta perde en çok bu oranda oynar
@export var hit_pitch_spread: float = 0.015  ## İsabette daha az: büyük oynama örs çınlamasını ezgi gibi duyurur
@export var hit_under_landing_db: float = -6.0   ## İsabet, ağır vuruşun inişine ya da çakışa binince: toplam ses tavanını aşmasın
@export var volume_spread: float = 1.0       ## Her çalışta gürlük en çok bu kadar oynar (dB)
@export var step_volume_spread: float = 1.5  ## Adımda daha çok: art arda aynı duyulmasın
@export var swing_delays: PackedFloat32Array = [0.0, 0.0, 0.033]   ## Kombonun her vuruşunda savurma ne kadar geç başlar (sn): 3. vuruş 90 ms'de değer, sesi 50-60 ms'de en gür
@export_group("Hazırlık")
@export var charge_fade_in: float = 0.12     ## Yumuşak girer: tuşu bir an geç bırakan komboda duyulmasın
@export var charge_fade_out: float = 0.06    ## Hazırlık bozulunca


func streams() -> Dictionary[StringName, Array]:
	return {SwordSounds.SWING: swings, SwordSounds.HIT: hits, SwordSounds.CHARGE: charges, SwordSounds.LANDING: landings, SwordSounds.SLAM: slams,
			SwordSounds.FINISH: finishes, SwordSounds.KILL: kills, SwordSounds.DASH: dashes, SwordSounds.BONE: bones, SwordSounds.HIDE: hides,
			SwordSounds.HELD: held, SwordSounds.LEAP: leaps, SwordSounds.STEP: steps}
