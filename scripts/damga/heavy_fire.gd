extends SwordFire
## Gün boyu, ağır vuruş yuvası: kılıç inince önünden alev yerde ileri koşar ve kısa süre duvar olarak yanar; değen tutuşur.
## Vuruşun hasarına, süresine ve alanına dokunmaz.

const GROW := 1.3

var _marks: Array[GroundMark] = []

@onready var _swing: AudioStreamPlayer = $Swing
@onready var _wall: AudioStreamPlayer = $Wall
@onready var _out: AudioStreamPlayer = $Out


func _ready() -> void:
	super()
	_swing.stream = _rules.swing_sound
	_wall.stream = _rules.wall_sound
	_out.stream = _rules.out_sound


func move_struck() -> void:
	_crescent(GROW)
	_swing.play()
	var surge := FlameSurge.new()
	surge.settings = _rules
	surge.position = player.global_position
	surge.marked.connect(func(mark: GroundMark) -> void: _marks.append(mark))
	surge.caught.connect(_stage.follow)
	surge.died_down.connect(_out.play)
	_put(surge)
	surge.run(player.global_position, player.combat.facing)
	if surge.cells > 0:
		_stage.raise_haze()
		_wall.play()


func clear() -> void:
	super()
	for node: Variant in _marks:
		if is_instance_valid(node):
			(node as Node).queue_free()
	_marks.clear()
