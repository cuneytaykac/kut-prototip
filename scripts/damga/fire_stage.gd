class_name FireStage
extends Node
## Takılı ateş Damgalarının ortak sahnesi: figürlere vuran ışık, sıcak hava, tutuşan gövdelerin ekleri ve yanan namlu.
## Bunlar dünyada bir tane olmalı (iki kenar ışığı üst üste biner, iki sıcak hava birbirinin alevini siler); etkiler burada buluşur.
## İlk ateş Damgası kurar, son çıkan kaldırır.

const NODE_NAME := "FireStage"

var player: Player
var settings: LivingFireSettings
var _members: Array[DamgaEffect] = []
var _blade_owners: Array[DamgaEffect] = []
var _fires: Dictionary[DamgaEffect, Array] = {}    ## Işık veren yerler: sol, sağ, zemin, güç
var _hot: Dictionary[DamgaEffect, Array] = {}      ## Üstünde hava titreyen yerler
var _bodies: Array[BurningBody] = []
var _light: FigureLight = FigureLight.new()
var _haze: HeatHaze
var _blade: BladeFire


static func join(effect: DamgaEffect, look: LivingFireSettings) -> FireStage:
	var stage := effect.get_parent().get_node_or_null(NODE_NAME) as FireStage
	if stage == null or stage.is_queued_for_deletion():
		stage = FireStage.new()
		stage.name = NODE_NAME
		stage.player = effect.player
		stage.settings = look
		effect.get_parent().add_child(stage)
	stage._members.append(effect)
	return stage


func _ready() -> void:
	_light.settings = settings
	add_child(_light)
	Events.room_entered.connect(func(_id: String, _title: String) -> void: clear())


func leave(effect: DamgaEffect) -> void:
	_members.erase(effect)
	_blade_owners.erase(effect)
	_fires.erase(effect)
	_hot.erase(effect)
	if _blade_owners.is_empty() and is_instance_valid(_blade):
		_blade.put_out()
	if _members.is_empty():
		clear()
		name = "Leaving"                     # aynı karede yeniden takılan kendi sahnesini kurar
		queue_free()


## Kılıç yanar; isteyen son Damga çıkınca söner
func burn_blade(effect: DamgaEffect, look: SwordFireSettings) -> void:
	_blade_owners.append(effect)
	if not is_instance_valid(_blade) and player.visual:
		_blade = BladeFire.new()
		_blade.player = player
		_blade.settings = look
		add_child(_blade)


func set_fires(effect: DamgaEffect, fires: Array[Vector4], hot: Array[Vector4]) -> void:
	if _members.has(effect):                 # çıkarılan etki silinene dek bir kez daha işler
		_fires[effect] = fires
		_hot[effect] = hot


func follow(enemy: Enemy) -> void:
	_bodies = _bodies.filter(func(old: Variant) -> bool: return is_instance_valid(old))
	var body := BurningBody.follow(enemy)
	if not _bodies.has(body):
		_bodies.append(body)


## Sıcak hava en son yakılan ateşten sonra, çıraktan önce çizilir
func raise_haze() -> void:
	var world := player.get_parent()
	if not is_instance_valid(_haze):
		_haze = HeatHaze.new()
		_haze.settings = settings
		world.add_child(_haze)
	world.move_child(_haze, player.get_index() - 1 if _haze.get_index() < player.get_index() else player.get_index())


func clear() -> void:
	for node: Variant in _bodies:
		if is_instance_valid(node):
			(node as Node).queue_free()
	_bodies.clear()
	_fires.clear()
	_hot.clear()
	_light.clear()
	if is_instance_valid(_haze):
		_haze.queue_free()
	if is_instance_valid(_blade):
		_blade.clear()


func _physics_process(_delta: float) -> void:
	var fires: Array[Vector4] = []
	var hot: Array[Vector4] = []
	for effect: DamgaEffect in _fires:
		fires.append_array(_fires[effect])
		hot.append_array(_hot[effect])
	if is_instance_valid(_haze):
		_haze.zones = hot
	for body: Variant in _bodies:
		if is_instance_valid(body) and (body as BurningBody).power() > 0.0:
			fires.append((body as BurningBody).fire())
	if is_instance_valid(_blade) and _blade.power > 0.0:
		fires.append(_blade.fire())
	_light.shine(fires, player)
