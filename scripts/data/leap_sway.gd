class_name LeapSway
extends Resource
## Sıçrama nesnesinin itişe karşılığı: itildiği yana bükülür, boşalır, sallanarak durur. Ağacınki ağır, yayınki kısa ve titrek.
## Uzaklık birim, süre saniye. Dibi hep yerindedir; en çok tepesi kayar.

@export_group("Bükülme")
@export var push: float = 4.5                ## Tepesi, oyuncunun gittiğinin ters yanına bu kadar kayar
@export var bend_time: float = 0.05          ## O kadar bükülmesi
@export var hold_time: float = 0.0           ## En bükülü hâlinde bu kadar kalır: göz o anı yakalasın
@export var drawn_time: float = 0.07         ## Gerilmiş kare bu kadar durur; sonra boşalmış kare
@export var period: float = 0.42             ## Bir gidip gelmesi
@export var time: float = 0.95               ## Durulması, bükülme dâhil
@export var calm: float = 2.0                ## Büyüdükçe salınım çabuk küçülür

@export_group("Dalların titremesi")
@export var shiver: float = 0.0              ## Boşalınca tepesi bu kadar titrer (birim); 0: titremez
@export var shiver_period: float = 0.07
@export var shiver_time: float = 0.3

@export_group("Kirişin titremesi")
@export var hum: float = 0.0                 ## Kirişin ortası bu kadar titrer; 0: kirişi yok
@export var hum_period: float = 0.07
@export var hum_from: float = 140.0          ## Kiriş resimde bu pikselin sağında

@export_group("Dökülen")
@export var shed: CrumbBurst                 ## Gövdesinden kopan birkaç kırıntı
@export var burst: CrumbBurst                ## Dallarından bir anda savrulan kül: itilince. Boşsa yok
@export var fall: CrumbBurst                 ## Dallarından süzülen kül: ilk geri dönüşte. Boşsa yok
@export var ash_above: float = 0.35          ## Kül, boyunun bu payından yukarıdaki dalların üstünde durur
@export var fall_colors: PackedColorArray


## Boşalmanın başladığı an, itildikten sonra
func loose_at() -> float:
	return bend_time + hold_time


## Boşalmadan `since` sonra kalan pay: 1 tam bükülü, eksi öbür yana geçmiş
func swing(since: float) -> float:
	return cos(TAU * since / period) * _fade(since)


## Tepesinin titremesi (birim)
func quiver(since: float) -> float:
	return shiver * sin(TAU * since / shiver_period) * maxf(1.0 - since / shiver_time, 0.0)


func string(since: float) -> float:
	return hum * sin(TAU * since / hum_period) * _fade(since)


func _fade(since: float) -> float:
	return pow(clampf(1.0 - since / (time - loose_at()), 0.0, 1.0), calm)
