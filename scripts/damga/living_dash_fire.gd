extends "res://scripts/damga/dash_fire.gd"
## Ateş Damgası'nın dash etkisi: dash ateşinin (dash_fire.gd) üstüne alev dalgası, figürlere vuran ışık, sıcak hava, yanık iz, savrulan kor ve
## kor kor dağılan kül ekler. Vuruş alanı, süreler ve hasar dash_fire.gd ile FireTrail'den gelir; burada değişmez.

var _live: LivingFireSettings
var _marks: Array[GroundMark] = []
var _stage: FireStage

@onready var _hum: AudioStreamPlayer = $Hum
@onready var _burst: AudioStreamPlayer = $Burst
@onready var _out: AudioStreamPlayer = $Out


func _ready() -> void:
	super()
	_live = _settings as LivingFireSettings
	_hum.stream = _live.hum_sound
	_burst.stream = _live.burst_sound
	_out.stream = _live.out_sound
	_stage = FireStage.join(self, _live)


func move_began(at: Vector2) -> void:
	var trail := LivingTrail.new()
	trail.settings = _settings
	trail.position = at
	trail.marked.connect(func(mark: GroundMark) -> void: _marks.append(mark))
	trail.caught.connect(_stage.follow)
	trail.burst.connect(_burst.play)
	trail.died_down.connect(_out.play)
	var world := player.get_parent()
	world.add_child(trail)
	world.move_child(trail, player.get_index())    # çırağın arkasında
	_stage.raise_haze()
	_trail = trail
	_trails = _trails.filter(func(old: Variant) -> bool: return is_instance_valid(old))
	_marks = _marks.filter(func(old: Variant) -> bool: return is_instance_valid(old))
	_trails.append(trail)
	_pour.play()
	_hum.play()


func clear() -> void:
	super()
	for node: Variant in _marks:
		if is_instance_valid(node):
			(node as Node).queue_free()
	_marks.clear()
	_hum.stop()


func removed() -> void:
	_stage.leave(self)


## Yanan her yer ışık kaynağıdır; ışık ve sıcak hava bunlardan okur
func _physics_process(_delta: float) -> void:
	var fires: Array[Vector4] = []
	for trail: Variant in _trails:
		if is_instance_valid(trail):
			fires.append_array((trail as LivingTrail).fires())
	_stage.set_fires(self, fires, fires)
