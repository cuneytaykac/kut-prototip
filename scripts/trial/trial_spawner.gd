class_name TrialSpawner
extends Node2D
## Isı denemesi: körmösleri doğurur, öleni yenisiyle değiştirir, aynı anda saldıranı sınırlar.
## Doğma yerleri bu düğümün Marker2D çocuklarıdır.

@export var config: HeatTrialConfig
@export var kormos_scene: PackedScene
@export var player: TrialPlayer

var target_count: int = 1
var _alive: Array[TrialKormos] = []
var _pending: Array[float] = []      ## Bekleyen doğumların kalan süreleri


func _ready() -> void:
	restart.call_deferred(target_count)


func alive() -> Array[TrialKormos]:
	return _alive


## Ortalığı temizler ve istenen sayıda körmösle baştan başlar
func restart(count: int) -> void:
	for k: TrialKormos in _alive:
		k.queue_free()
	_alive.clear()
	_pending.clear()
	target_count = count
	for i in count:
		_spawn()


func _physics_process(delta: float) -> void:
	for i in range(_pending.size() - 1, -1, -1):
		_pending[i] -= delta
		if _pending[i] <= 0.0:
			_pending.remove_at(i)
			_spawn()


func may_attack() -> bool:
	var attackers := 0
	for k: TrialKormos in _alive:
		if k.is_attacking():
			attackers += 1
	return attackers < config.max_attackers


func _spawn() -> void:
	var kormos := kormos_scene.instantiate() as TrialKormos
	kormos.config = config
	kormos.player = player
	kormos.attack_permit = may_attack
	kormos.position = _pick_slot()
	kormos.died.connect(_on_died)
	_alive.append(kormos)
	add_child(kormos)


func _on_died(kormos: TrialKormos) -> void:
	_alive.erase(kormos)
	_pending.append(config.respawn_time)


## Oyuncuya fazla yakın olmayan boş yerlerin en yakını: yenisi görünür ama üstüne doğmaz
func _pick_slot() -> Vector2:
	var best := Vector2.ZERO
	var best_score := INF
	for child: Node in get_children():
		var slot := child as Marker2D
		if slot == null:
			continue
		var gap := absf(slot.global_position.x - player.global_position.x)
		var score := gap
		if gap < config.min_spawn_distance:
			score += 10000.0
		for k: TrialKormos in _alive:
			if absf(k.global_position.x - slot.global_position.x) < 50.0:
				score += 1000.0
		if score < best_score:
			best_score = score
			best = slot.position
	return best
