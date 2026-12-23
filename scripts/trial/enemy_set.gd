class_name EnemySet
extends Resource
## Test odasında birlikte denenen düşmanlar (EnemySwitch, F3).

@export var title: String
@export var scenes: Array[PackedScene]       ## Boşsa odanın kendi düşmanları, kendi yerlerinde
@export var spots: PackedVector2Array        ## scenes ile aynı sırada
@export var player_spot: Vector2
@export var respawns: bool = true            ## Kapalı: ölen geri gelmez, dövüş biter
