class_name HeavySounds
extends Node
## Bozkır denemesi: beş ağır an. Balta yere saplanır, domuz duvara çarpar, oyuncu can kaybeder, düşman küle döner, Körmös gökten iner.
## Oyuncu ve düşman yalnız haber verir; ne zaman, nereden, ne kadar gür çalacağına burası karar verir.

const AXE := &"balta_yer"
const CRASH := &"domuz_duvar"
const WOUND := &"can_gitti"
const ASH := &"dusman_kul"
const FALL := &"gok_in"
const MOST_VARIANTS := 6

var rules: FeelRules
var sounds: Dictionary[StringName, VariedSound] = {}
var _tick: int = 0
var _hurt_at: int = -9                       ## Oyuncunun son can kaybettiği an
var _axes: Array[Axe] = []                   ## Yere inmekte olan ve yeni inen baltalar
var _falls: Array[Vector3] = []              ## Yer ve sese kalan süre (z)


class Axe:
	var kormos: Kormos
	var tick: int
	var voice: AudioStreamPlayer2D


func setup(player: Player, with_rules: FeelRules) -> void:
	rules = with_rules
	process_physics_priority = 3             # oyuncudan ve düşmandan sonra: o karede parry tuttu mu, can gitti mi bellidir
	for spec: SoundSpec in rules.sounds:
		var sound := VariedSound.new()
		sound.name = String(spec.kind)
		sound.variants = _files(spec.kind)
		sound.volume_db = spec.volume_db
		sound.pitch_spread = spec.pitch_spread
		sound.volume_spread = spec.volume_spread
		sound.voices = spec.voices
		add_child(sound)
		sounds[spec.kind] = sound
	player.hurt.connect(func() -> void:
		_hurt_at = _tick
		sounds[WOUND].play())


func leave_room() -> void:
	_axes.clear()
	_falls.clear()


func join(enemy: Enemy) -> void:
	var ash := enemy.get_node_or_null(^"Visual/AshDissolve") as AshDissolve
	if ash:
		ash.began.connect(func() -> void: _play(ASH, enemy.global_position))
	if enemy is Boar:
		(enemy as Boar).crashed.connect(func() -> void: _play(CRASH, enemy.global_position))
	elif enemy is Kormos and not enemy is KormosYeni:       # yeni baltalının baltası kendi sesiyle (KormosYeniSounds)
		(enemy as Kormos).state_changed.connect(_on_state_changed.bind(enemy))


## Gökten iniş başladı; ses inişe fall_sound_time kala başlar
func set_off(enemy: Enemy, time: float) -> void:
	_falls.append(Vector3(enemy.position.x, enemy.position.y, time - rules.fall_sound_time))


func _on_state_changed(state: Kormos.State, kormos: Kormos) -> void:
	if state == Kormos.State.STRIKE:
		var axe := Axe.new()
		axe.kormos = kormos
		axe.tick = _tick
		_axes.append(axe)
		return
	for axe: Axe in _axes.duplicate():       # karşılandı ya da kesildi: balta yere değmedi
		if axe.kormos == kormos and state == Kormos.State.STAGGER:
			_axes.erase(axe)
			if axe.voice:
				axe.voice.stop()


func _physics_process(delta: float) -> void:
	for i in range(_falls.size() - 1, -1, -1):
		_falls[i].z -= delta
		if _falls[i].z <= TimedClip.TOLERANCE:
			_play(FALL, Vector2(_falls[i].x, _falls[i].y))
			_falls.remove_at(i)
	for axe: Axe in _axes.duplicate():
		if not is_instance_valid(axe.kormos) or axe.kormos.dead or axe.kormos.state != Kormos.State.STRIKE:
			_axes.erase(axe)
		elif axe.voice == null and _tick > axe.tick:      # ilk kare yalnız karşılanabilir, darbe sonrakinde işler
			axe.voice = _play(AXE, axe.kormos.global_position, rules.axe_on_hit_db if _tick - _hurt_at <= 1 else 0.0)
	_tick += 1


func _play(kind: StringName, place: Vector2, gain_db: float = 0.0) -> AudioStreamPlayer2D:
	return sounds[kind].play_from(place, rules.pan, gain_db)


func _files(kind: StringName) -> Array:
	var found := []
	for i in range(1, MOST_VARIANTS + 1):
		var path := "%s/%s_%d.wav" % [rules.sound_folder, kind, i]
		if ResourceLoader.exists(path):
			found.append(load(path))
	return found
