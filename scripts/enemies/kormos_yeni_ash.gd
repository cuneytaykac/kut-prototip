class_name KormosYeniAsh
extends AshDissolve
## Yeni baltalının yığınının külü: oyunun kül efekti; yalnız altında zemin olmayan yerdeki tanecik havada yığılmaz, düşer.

var support := Vector2(-INF, INF)             ## Altında zemin olan aralık (dünya x)


func _fall(grain: Grain, delta: float) -> void:
	if grain.position.x >= support.x and grain.position.x <= support.y:
		super(grain, delta)
		return
	grain.velocity.y += gravity * delta
	grain.position += grain.velocity * delta
