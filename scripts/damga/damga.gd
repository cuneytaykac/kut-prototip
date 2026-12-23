class_name Damga
extends Resource
## Damga: kurtarılan canın silaha kazıdığı işaret. Bir harekete (yuva) bir boyun gücünü ekler.
## Yeni Damga = yeni .tres + etkisini çalıştıran sahne (kökü DamgaEffect). Yuvalar ve hareket kodu değişmez.

enum Slot { COMBO, HEAVY, DASH }
enum Tribe { SUN, SKY, SEA }                 ## Gün: ateş · Gök: şimşek · Deniz: don

@export var id: StringName
@export var title: String
@export var slot: Slot
@export var tribe: Tribe
@export var mark_color: Color = Color(1.0, 0.36, 0.1)   ## Kılıçtaki işaretin rengi
@export var effect: PackedScene
@export var settings: Resource               ## Etkinin sayıları; türünü etki bilir
