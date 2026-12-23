class_name HoldRules
extends Resource
## Ağır vuruş için tuşu basılı tutmanın kuralı (PlayerCombat; data/player_hold.tres)

@export var time: float = 0.35               ## Bu kadar basılı tutulunca ağır vuruş başlar (sn)
@export var after_strike: bool = true        ## Açık: süre, basışın çıkardığı vuruş bitince işler, hazırlık hemen görünür. Kapalı: eski kural, süre basıldığı andan işler
@export var show_time: float = 0.2           ## Yalnız eski kuralda: hazırlık bu kadar basılı tutulunca görünür (sn)
