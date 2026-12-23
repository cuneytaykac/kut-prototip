class_name TotemEffect
extends Node
## Takılı bir Totem'in etkisi. TotemSlots kurar; oyuncunun ve düşmanların sinyallerini kendisi dinler, silinince bağları kopar.

var player: Player
var totem: Totem


## Yuvadan çıktı, silinmeden önce: dünyada bıraktıklarını toplar
func removed() -> void:
	pass
