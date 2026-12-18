class_name DustBurst
extends Resource
## Ayak altından kalkan tek bir toz bulutunun ayarı. Hızlar birim/sn.

@export var count: int = 6
@export var side_speed: float = 40.0    ## Yanlara en yüksek hız
@export var rise_speed: float = 14.0    ## Yukarı en yüksek hız
@export var size: int = 3               ## En büyük parçacığın başlangıç boyu (birim)
@export var lifetime: float = 0.28
