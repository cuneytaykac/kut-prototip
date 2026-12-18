class_name TrialStrike
extends Resource
## Isı denemesi: tek bir vuruşun sayıları. Süreler saniye, boyutlar piksel, açılar derece.
## startup = hazırlık, active = vuruş alanı açık, recovery = toparlanma

@export_group("Süre")
@export var startup: float = 0.05
@export var active: float = 0.08
@export var recovery: float = 0.14

@export_group("Etki")
@export var damage: int = 1
@export var heat: float = 6.0                  ## İsabet başına silaha eklenen ısı
@export var knockback: float = 80.0
@export var lunge: float = 70.0                ## Vuruşla birlikte ileri adım hızı

@export_group("Alan")
@export var hitbox_size: Vector2 = Vector2(24, 18)
@export var hitbox_offset: Vector2 = Vector2(16, -16)

@export_group("His")
@export var hitstop: float = 0.045             ## İsabette oyunun duraksaması
@export var shake: float = 0.0                 ## İsabette kamera sarsıntısı (piksel)
@export var swing_from: float = -80.0          ## Kılıç kutusunun açısı: başlangıç (eksi = yukarı)
@export var swing_to: float = 35.0             ## Kılıç kutusunun açısı: bitiş
