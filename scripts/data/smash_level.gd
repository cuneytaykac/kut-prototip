class_name SmashLevel
extends Resource
## Kırılmanın gücü: denemede F10 ile seçilir.

@export var title: String = "Sert"
@export var slam_hitstop: float = 0.12       ## Taştan sıçrayıp çakınca duraklama (sn)
@export var slam_shake: float = 4.0          ## Aşağı yönlü tek sarsıntı (piksel)
@export var slam_shake_time: float = 0.18
@export var wall_hitstop: float = 0.05       ## Çatlak perde kırılınca; sonra hız aynen sürer
@export var wall_shake: float = 2.5          ## Vuruşun yönüne
@export var wall_shake_time: float = 0.12
@export var pieces: float = 1.0              ## Parça sayısı bu katla çarpılır
