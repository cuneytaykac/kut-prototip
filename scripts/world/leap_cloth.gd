class_name LeapCloth
extends Sprite2D
## Sıçrama nesnesinin al bezi. Rüzgârla dalgalanır; oyuncu tutma alanındayken canlanır, fırlatınca savrulur.

const NEAR := 0.45                           ## Oyuncu yanındayken savrulma payı
const RISE := 9.0                            ## Canlanma hızı (sn başına)
const FALL := 1.6                            ## ve durulma

var stir: float = 0.0                        ## 0 yalnız rüzgâr, 1 fırlatma anı
var _near: bool = false


func show_near(near: bool) -> void:
	_near = near


func fling() -> void:
	stir = 1.0


func _process(delta: float) -> void:
	var goal := NEAR if _near else 0.0
	stir = move_toward(stir, goal, delta * (RISE if stir < goal else FALL))
	(material as ShaderMaterial).set_shader_parameter(&"stir", stir)
