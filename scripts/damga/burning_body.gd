class_name BurningBody
extends Node2D
## Yanan düşmanın yaşayan ateş ekleri: arkasında savrulan korlar, ışık kaynağı olması ve yanarken ölürse külünün kor kor dağılması.
## Alevleri EnemyBurn çizer; bu yalnız onu izler.

const NODE_NAME := "BurningBody"
const EMBER_ASH := preload("res://assets/effects/ember_ash.gdshader")
const EMBER_RATE := 26.0                     ## Saniyede savrulan kor
const ASH_EMBERS := 0.16                     ## Aşınan parçaların bu payından kor kopar

var enemy: Enemy
var _embers: WindEmbers = WindEmbers.new()
var _ash: AshDissolve
var _was_burning: bool = false               ## Ölürken alev almış mıydı
var _seen: int = 0                           ## Kor için bakılan son parça


static func follow(target: Enemy) -> BurningBody:
	var body := target.get_node_or_null(NODE_NAME) as BurningBody
	if body == null:
		body = BurningBody.new()
		body.name = NODE_NAME
		body.enemy = target
		target.add_child(body)
	return body


func _ready() -> void:
	add_child(_embers)
	_was_burning = true
	for node: Node in enemy.find_children("*", "Node2D", true, false):
		if node is AshDissolve:
			_ash = node as AshDissolve


func _burn() -> EnemyBurn:
	return enemy.get_node_or_null(EnemyBurn.NODE_NAME) as EnemyBurn


func power() -> float:
	var burn := _burn()
	return burn.power if burn else 0.0


## Işık kaynağı olarak yeri: sol, sağ, yükseklik, güç
func fire() -> Vector4:
	var shape := enemy.hurtbox.get_node(^"CollisionShape2D") as CollisionShape2D
	var half := shape.shape.get_rect().size / 2.0
	var at := shape.global_position
	return Vector4(at.x - half.x * 0.6, at.x + half.x * 0.6, at.y - half.y + 5.0, minf(power(), 1.2) * 0.85)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	var burn := _burn()
	if not enemy.dead:
		_was_burning = burn != null and burn.is_burning()
		_embers.floor_y = enemy.global_position.y
	if burn and burn.power > 0.1 and WindEmbers.dice.randf() < EMBER_RATE * delta and not burn.points.is_empty():
		var from := burn.to_global(burn.points[WindEmbers.dice.randi() % burn.points.size()])
		_embers.emit(from - Vector2(WindEmbers.dice.randf_range(-3.0, 3.0), WindEmbers.dice.randf_range(2.0, 14.0)), Vector2(enemy.velocity.x * 0.25 + WindEmbers.dice.randf_range(-25.0, 25.0), WindEmbers.dice.randf_range(-70.0, -20.0)), WindEmbers.dice.randf_range(0.4, 0.9))
	if enemy.dead and _was_burning and _ash and _ash.is_playing():
		_burn_ash()
	elif not enemy.dead and burn == null and _embers.count() == 0:
		queue_free()


## Figür dağılırken sınırı kor gibi yanar, aşınan yerden kor kopar
func _burn_ash() -> void:
	if _ash._material.shader != EMBER_ASH:
		_ash._material.shader = EMBER_ASH    # değişkenleri aynı, yalnız sınırı farklı
		_seen = 0
	var sunk: float = _ash._material.get_shader_parameter(&"sink")
	var burn := _burn()
	if burn:                                 # alev, çöken gövdeyle iner; havada asılı kalmaz
		var lowered := sunk * _ash._scale
		burn._wall.position.y = lowered
		for flames: FlameRow in burn._flames.values():
			flames.position.y += lowered
	while _seen < _ash._next:
		if WindEmbers.dice.randf() < ASH_EMBERS:
			var at := _ash._sprite.to_global(_ash._sources[_seen].position + Vector2(0.0, sunk))
			_embers.emit(Vector2(at.x, minf(at.y, _embers.floor_y - 1.0)), Vector2(WindEmbers.dice.randf_range(-28.0, 28.0), WindEmbers.dice.randf_range(-75.0, -15.0)), WindEmbers.dice.randf_range(0.25, 0.6))
		_seen += 1
