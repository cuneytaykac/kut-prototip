class_name TrialHit
extends RefCounted
## Isı denemesi: bir vuruşun bilgisi. Vurulan taraf vuruşu yediyse `landed` alanını işaretler;
## saldıran buna bakıp aynı atılmada ikinci kez saymaz.

var damage: int = 1
var direction: float = 1.0        ## Vuruşun gittiği yön (-1 sol, 1 sağ)
var knockback: float = 0.0
var landed: bool = false          ## false: atılma ya da dokunulmazlıkla boşa gitti


static func create(p_damage: int, p_direction: float, p_knockback: float) -> TrialHit:
	var hit := TrialHit.new()
	hit.damage = p_damage
	hit.direction = p_direction
	hit.knockback = p_knockback
	return hit
