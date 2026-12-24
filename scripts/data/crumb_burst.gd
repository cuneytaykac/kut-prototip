class_name CrumbBurst
extends Resource
## Tek bir kırıntı ve kül savruluşunun ayarı (Crumbs). Hızlar birim/sn: en yavaş ve en hızlı tane.

@export var crumbs: int = 14                 ## Taş ve toprak kırıntısı: düşer, seker, yatar
@export var ash: int = 10                    ## Kül tanesi: hafif, havada süzülüp söner
@export var size: Vector2 = Vector2(0.45, 1.0)   ## Kırıntının boyu (birim), en ufağı ve en irisi
@export var ash_size: Vector2 = Vector2(0.25, 0.25)
@export var side_speed: Vector2 = Vector2(10, 90)
@export var rise_speed: Vector2 = Vector2(15, 110)
@export var lifetime: Vector2 = Vector2(0.4, 0.8)
@export var strays: float = 0.2              ## Tek yana savrulurken bu kadarı ters yana, yarı hızla gider
