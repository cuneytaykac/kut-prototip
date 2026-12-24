class_name AxeDrop
extends Node2D
## Bozkır denemesi: kalkan baltayı vuruşuyla düşüren oyuncu bunu görür ve duyar: kıvılcım, demir sesi, kısa donma.

const CLASHES: Array[AudioStream] = [
	preload("res://assets/trial/parry_1.wav"),
	preload("res://assets/trial/parry_2.wav"),
	preload("res://assets/trial/parry_3.wav"),
]

var rules: FeelRules
var _player: Player
var _sparks := ParrySparks.new()
var _sound := VariedSound.new()


func setup(player: Player, with_rules: FeelRules) -> void:
	_player = player
	rules = with_rules
	z_index = 1
	add_child(_sparks)
	_sound.variants = CLASHES
	_sound.volume_db = rules.drop_db
	_sound.pitch_spread = rules.drop_sparks.pitch_spread
	add_child(_sound)


func watch(kormos: Kormos) -> void:
	kormos.axe_dropped.connect(_show.bind(kormos))


func _show(kormos: Kormos) -> void:
	_sparks.burst(kormos.global_position + Vector2(kormos.facing * rules.drop_place.x, rules.drop_place.y), -kormos.facing, rules.drop_sparks)
	_sound.play()
	_player.fx.hitstop(rules.drop_stop, true)
