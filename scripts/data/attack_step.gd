class_name AttackStep
extends Resource
## R4 — Kombodaki tek vuruş. Süreler saniye, boyutlar piksel.
## startup = hazırlık, active = vuruş alanı açık, recovery = toparlanma

@export var startup: float = 0.05
@export var active: float = 0.08
@export var recovery: float = 0.14
@export var damage: int = 1
@export var hitbox_size: Vector2 = Vector2(24, 18)
@export var hitbox_offset: Vector2 = Vector2(16, -16)
@export var lunge: float = 70.0       ## Vuruşla birlikte ileri adım hızı
@export var knockback: float = 80.0
@export var heavy: bool = false       ## Bitirici: daha uzun duraksama ve kamera sarsıntısı
@export var crushing: bool = false    ## Ağır vuruş ve yere çakış: iri düşmanı (Kül Domuzu) da sersemletir
@export var hitstop: float = 0.0      ## İsabette duraksama (sn); 0: PlayerFx'in ortak değeri
@export var shake: float = 0.0        ## İsabette kamera sarsıntısı (piksel); 0: PlayerFx'in ortak değeri
