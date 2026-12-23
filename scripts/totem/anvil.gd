class_name Anvil
extends TotemEffect
## Örs: sersem ya da açıktaki düşmana inen her vuruş kombonun son vuruşu sayılır: onun hasarını verir, kombodaki Damga'yı çalıştırır.
## İtmesi büyümez. Açıktaki düşman örsteki demir gibi kızarır; kızarma ile hasar aynı soruya bakar (Enemy.is_open).

var _glows: Dictionary[int, HotBody] = {}    ## Düşmanın kimliği → kızarması
var _sparks: ParrySparks = ParrySparks.new()

@onready var _rules: AnvilRules = totem.settings as AnvilRules


func _ready() -> void:
	add_child(_sparks)
	player.combat.hit_aimed.connect(_on_hit_aimed)


func _on_hit_aimed(target: Hurtbox, hit: HitData) -> void:
	var enemy := target.get_parent() as Enemy
	if enemy == null or not enemy.is_open():
		return
	hit.damage = maxi(hit.damage, player.combat.combo.steps[-1].damage)
	hit.finisher = true
	var box := target.get_node(^"CollisionShape2D") as CollisionShape2D
	var near := box.global_position.x - hit.direction * box.shape.get_rect().size.x * 0.25
	_sparks.burst(Vector2(near, player.combat.hitbox.global_position.y), -hit.direction, _rules.sparks)


func _process(_delta: float) -> void:
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var enemy := node as Enemy
		var id := enemy.get_instance_id()
		if enemy.is_open() and not is_instance_valid(_glows.get(id)):
			_glows[id] = HotBody.wrap(enemy, _rules)


func glow_of(enemy: Enemy) -> HotBody:
	return _glows.get(enemy.get_instance_id())


func removed() -> void:
	for glow: Variant in _glows.values():
		if is_instance_valid(glow):
			(glow as HotBody).put_out()
	_glows.clear()
