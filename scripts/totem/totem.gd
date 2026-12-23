class_name Totem
extends Resource
## Totem: koşu boyunca takılan, oynayışı değiştiren kural. Yeni Totem = yeni .tres + etkisini çalıştıran sahne (kökü TotemEffect).
## Eski altı Totem (Loadout, TotemDefinition) bundan ayrıdır.

@export var id: StringName
@export var title: String
@export var effect: PackedScene
@export var settings: Resource               ## Etkinin sayıları; türünü etki bilir
