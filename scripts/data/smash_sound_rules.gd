class_name SmashSoundRules
extends Resource
## Kırılma sesleri (data/trial/smash_sounds.tres). Dosyalar adıyla aranır: ad_1.wav, ad_2.wav...; yoksa o ses susar.
## Çakışta birkaç ses üst üste biner: kısılmazsa patlar. Sayılar ses oturumunun ölçüsüdür (art_src/audio/ses_listesi.md).

@export_dir var folder: String = "res://assets/audio/smash"
@export var ground_db: float = -3.0          ## yer: çakışta yer çatlar
@export var body_db: float = -5.0            ## govde: çakışla ölen düşman parçalanır
@export var body_delay: float = 0.015
@export var slam_db: float = -8.0            ## O anda çalan çakış sesi (oyuncunun)
@export var hit_db: float = -12.0            ## ve isabet
@export var break_db: float = 0.0            ## kir_*: kırılan eşya ve perde; ağırlık farkı dosyanın içindedir
@export var chip_db: float = 0.0             ## kiymik
@export var rock_db: float = -13.0           ## kaya: kılıç düz kayaya değer; düşman isabetinin altında kalır
@export var heavy_rock_db: float = -10.0     ## ve ağır vuruşta
@export var grip_db: float = -9.0            ## kiymik: el duvara tutunur
@export var kick_db: float = -12.0           ## kaya: ayak duvarı iter
@export var wood_grip_db: float = -6.0       ## parca_tahta: el kütüğe tutunur; taştakiyle aynı gürlükte duyulur
@export var wood_kick_db: float = -4.0       ## ayak kütüğü iter
@export var wood_db: float = -5.0            ## kılıç kütüğe değer
@export var heavy_wood_db: float = -2.0      ## ve ağır vuruşta
@export var launch_db: float = 0.0           ## firla: taş oyuncuyu fırlatır
@export var grass_db: float = 0.0            ## ot: biçilen ot
@export var pitch_spread: float = 0.04       ## Çakış anı dışında perde en çok bu oranda oynar
@export var tread_db: float = -13.0           ## Basamaktan inen ya da çıkan Körmös'ün yere basışı
@export var pan: float = 0.5                 ## Sesin geldiği yana kayışı (0: ortada). Ekranın kenarında iki kulak arası yaklaşık 4 dB

@export_group("Yere düşen parça")
@export var knock_areas: Array[float] = [70.0, 35.0, 15.0]     ## Parça en az bu kadarsa (birim kare, iriden ufağa)
@export var knock_levels: Array[float] = [-4.0, -8.0, -12.0]   ## bu düzeyde çalar (dB); sonuncudan ufağı susar
@export var most_knocks: int = 3             ## Bir eşyadan en çok bu kadar parça duyulur
@export var most_wall_knocks: int = 5        ## ve perdeden
@export var knock_gap: float = 0.05          ## İki parça sesinin arası en az (sn)


## Bu büyüklükteki parçanın düzeyi; susacaksa -INF
func knock_level(area: float) -> float:
	for i in knock_areas.size():
		if area >= knock_areas[i]:
			return knock_levels[i]
	return -INF
