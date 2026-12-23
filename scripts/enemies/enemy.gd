class_name Enemy
extends CharacterBody2D
## Düşmanların ortak temeli (Parça 3.6). İstatistikler EnemyStats kaynağından gelir.
## Hurtbox üzerinden vurulur, TargetDetector ile oyuncuyu görür (oyuncuyu kendisi aramaz).
## Ölünce kıvılcım saçar ve Events.enemy_killed yayar (odaya dönünce dirilmesin diye).
## Test odasında "respawns" açıksa 3 sn sonra yeniden doğar.

const SPARK_SCENE := preload("res://scenes/kut_spark.tscn")
const GROUP_ALL := &"enemies"

@export var stats: EnemyStats
@export var respawns: bool = false         ## Sadece test odasında açık
@export var respawn_time: float = 3.0

var hp: int
var max_hp: int = 0           ## 0: stats.max_hp. Yükleyici ağaca girmeden önce değiştirebilir (LDtk "Hp")
var dead: bool = false
var spawn_position: Vector2
var base_color: Color
var entity_iid: String = ""   ## LDtk varlık kimliği (yükleyici verir)
var _knock_timer: float = 0.0

@onready var body: ColorRect = get_node_or_null(^"Body") as ColorRect   ## Renkli kutu; resimli düşmanda yok
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var detector: TargetDetector = $Detector


func _ready() -> void:
	add_to_group(GROUP_ALL)
	if max_hp <= 0:
		max_hp = stats.max_hp
	hp = max_hp
	spawn_position = global_position
	if body:
		base_color = body.color
	hurtbox.hit_received.connect(take_hit)


func target() -> Player:
	return detector.target


## Açığının bitmesine kalan süre (sn), sersemlik de açıktır; 0: açık değil. Açığı olan düşman doldurur
func open_left() -> float:
	return 0.0


func is_open() -> bool:
	return not dead and open_left() > 0.0


func apply_gravity(delta: float) -> void:
	if stats.uses_gravity and not is_on_floor():
		velocity.y = minf(velocity.y + stats.gravity * delta, 400.0)


## attacker verilirse vuruş parry ile karşılanabilir
func damage_overlapping(area: Area2D, amount: int, corruption: int = 0, attacker: Enemy = null, parry_only: bool = false) -> void:
	# Saldırı alanına giren Hurtbox'lara vuruş gönder
	for a: Area2D in area.get_overlapping_areas():
		var hb := a as Hurtbox
		if hb:
			var hit := HitData.create(amount, signf(hb.global_position.x - global_position.x), 0.0, global_position.x, corruption)
			hit.attacker = attacker
			hit.parry_only = parry_only
			hb.receive_hit(hit)


func take_hit(hit: HitData) -> void:
	if dead:
		return
	var damage := hit.damage
	if stats.is_corruption_creature and Loadout.has_totem(&"crack_breaker"):
		damage += 1  # Çatlak Kıran
	hp -= damage
	velocity.x = hit.direction * hit.knockback * stats.knockback_mult
	_knock_timer = 0.12
	_show_hit()
	_on_hit(hit.direction)
	if hp <= 0:
		_die()


## Yanık (Ateş Damgası): yalnız canı eksilir. Hamlesini kesmez, itmez, sersemletmez, parlatmaz
func take_burn(damage: int) -> void:
	if dead:
		return
	hp -= damage
	if hp <= 0:
		var speed := velocity.x
		_die()
		velocity.x = speed                   # koşarken ölen domuz kayarak dağılır


## Görünüş üçlüsü: kutulu düşmanın hâli; resimli düşman kendininkini yazar
func _show_hit() -> void:
	body.color = Color.WHITE
	var tw := create_tween()
	tw.tween_property(body, "color", current_color(), 0.12)


## Dönen tween bitince düşman silinir (respawns kapalıysa)
func _show_death() -> Tween:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	return tw


func _show_alive() -> void:
	body.color = base_color
	modulate.a = 1.0


## Vuruşu karşılandı; karşılanabilen düşman doldurur
func parried(_by: Node2D, _rules: ParrySettings) -> void:
	pass


## Alt sınıflar ihtiyaç duyarsa doldurur
func _on_hit(_dir: float) -> void:
	pass


func _on_respawn() -> void:
	pass


func current_color() -> Color:
	return base_color


func _die() -> void:
	dead = true
	hurtbox.active = false
	velocity = Vector2.ZERO
	_drop_sparks()
	Events.enemy_killed.emit(entity_iid)
	var tw := _show_death()
	if not respawns:
		tw.tween_callback(queue_free)
		return
	await get_tree().create_timer(respawn_time).timeout
	global_position = spawn_position
	hp = max_hp
	_show_alive()
	dead = false
	hurtbox.active = true
	_on_respawn()


func _drop_sparks() -> void:
	# Kıvılcımlar yukarı doğru saçılır, sonra yere düşer
	var count := stats.spark_drop + int(Loadout.has_totem(&"spark_apprentice")) + int(Loadout.has_resonance(&"kut"))
	for i in count:
		var sp := SPARK_SCENE.instantiate() as KutSpark
		sp.position = global_position + Vector2(0, -10)
		sp.velocity = Vector2(randf_range(-90.0, 90.0), randf_range(-220.0, -130.0))
		get_parent().add_child.call_deferred(sp)
