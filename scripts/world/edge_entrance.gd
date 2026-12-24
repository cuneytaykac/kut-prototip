class_name EdgeEntrance
extends EnemyEntrance
## Yürüyerek gelenler: ekranın kenarının hemen dışından. Okçu kendisi yürür, domuz koşarak dalar.

const OUTSIDE := 20.0                        ## Ekranın bu kadar dışında başlar
const APART := 34.0
const SEEN := 34.0                           ## Domuz ekranın bu kadar içinde görünmüş sayılır

var side: float = 1.0
var _hidden: Array[Boar] = []                ## Henüz görünmemiş domuzlar


## refit(düşman, x): o x'te yere koyar
func bring(enemies: Array[Enemy], refit: Callable) -> void:
	super(enemies, refit)
	for i in enemies.size():
		_refit.call(enemies[i], _edge() + side * (OUTSIDE + i * APART))
		_step_in(enemies[i])
		if enemies[i] is Boar:
			(enemies[i] as Boar).entering = true
			_hidden.append(enemies[i])


func _physics_process(_delta: float) -> void:
	_hidden = _hidden.filter(func(boar: Variant) -> bool: return is_instance_valid(boar) and not _is_seen(boar))
	if _hidden.is_empty():
		queue_free()


func _edge() -> float:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	return view.end.x if side > 0.0 else view.position.x


## Göründüyse koşuya hazırlanabilir
func _is_seen(boar: Boar) -> bool:
	if (_edge() - boar.position.x) * side < SEEN:
		return false
	boar.entering = false
	return true
