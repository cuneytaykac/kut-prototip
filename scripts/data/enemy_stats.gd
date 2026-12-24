class_name EnemyStats
extends Resource
## R4 — Düşman istatistikleri (data/enemies/*.tres)

@export var max_hp: int = 4
@export var spark_drop: int = 3           ## Yenilince saçılan Kut Kıvılcımı
@export var knockback_mult: float = 0.6
@export var uses_gravity: bool = true
@export var gravity: float = 900.0
@export var parry_feel: ParrySettings     ## Vuruşu karşılanınca çarpmanın ağırlığı. Boşsa PlayerParry.settings: sert; hafif istenirse data/player_parry.tres
@export var parry_contact: Vector2        ## Karşılanınca silahların değdiği yer, çırağın ayağına göre (bakılan yönde). Sıfırsa ParrySettings.contact
@export var is_corruption_creature: bool = false  ## Çatlak Kıran bu yaratıklara +1 hasar verir
@export var awareness: AwarenessSettings  ## Devriye, görüş, duyma, unutma (Kül Bozkırı denemesi). Boşsa görüş alanına gireni hep bilir
