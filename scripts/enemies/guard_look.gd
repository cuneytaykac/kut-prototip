class_name GuardLook
extends Node2D
## Savunan Körmös'ün görünüşü (GuardRules): boyu biraz büyük; duruşta kendi pozu görünür (balta önde, ağzı yukarı).
## Sekmede küçük kıvılcım ve kısa duraksama; demir kırılınca kıymıklar omuzdan saçılır.
## Omuzdaki dağ parçası (GuardPieceView) GuardRules.piece_on ile açılır; kapalıyken savunan sıradan Körmös'ün omuz demiriyle görünür, düşen yarı olmaz. Yalnız görüntü.

var piece: GuardPieceView                    ## Omuzdaki dağ parçası; piece_on kapalıyken yalnız omuzun yerini verir

var _kormos: Kormos
var _guard: KormosGuard
var _rules: GuardRules
var _pose: Node2D
var _sparks := ParrySparks.new()
var _shards := IronShards.new()
var _braced: bool = false


func _init(kormos: Kormos) -> void:
	_kormos = kormos
	_guard = kormos.guard
	_rules = _guard.rules
	kormos.ready.connect(_dress)


func _dress() -> void:
	var visual := _kormos.visual
	visual.figure.scale *= _rules.size
	if _rules.pose:
		_pose = _rules.pose.instantiate() as Node2D
		for layer: Sprite2D in _pose.get_children():
			layer.material = visual.body_material()
		visual.figure.add_child(_pose)
		visual.guard_figure = _pose
	piece = GuardPieceView.new(_kormos, _pose)
	add_child(piece)
	add_child(_sparks)
	add_child(_shards)
	_guard.bounced.connect(_on_bounced)
	_guard.iron_broke.connect(_on_iron_broke)


func _process(_delta: float) -> void:
	if piece == null or _kormos.dead:
		return
	var braces := _guard.in_stance() and _kormos.state <= Kormos.State.WALK
	if braces:
		_kormos.visual.brace()
	elif _braced and _kormos.state <= Kormos.State.WALK and is_posed():
		_kormos.visual.stand()                   # poz hâlâ görünüyorsa: irkilme ya da hamle resmi çıktıysa ona dokunmaz
	_braced = braces


## Savunma pozu görünüyor
func is_posed() -> bool:
	return _pose != null and _pose.visible


func _on_bounced(hit: HitData) -> void:
	var player := _kormos.target()
	var at := _kormos.global_position + Vector2(-hit.direction * 12.0, -24.0)
	piece.flare()
	if _rules.spark:
		_sparks.burst(at, -hit.direction, _rules.spark)
	if player and _rules.hitstop > 0.0:
		player.fx.hitstop(_rules.hitstop)


func _on_iron_broke(direction: float) -> void:
	_shards.burst(piece.shoulder(), _rules.shard_radius, direction, _kormos.global_position.y)
	if _rules.piece_on:
		piece.drop(direction)
