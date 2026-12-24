class_name BoarVisual
extends Node2D
## Kül Domuzu'nun görünüşü: bütün hareketler tek sayfada tek parça kare, göz ışığı ayrı resim.
## Davranış (boar.gd) yalnız açık işlevleri çağırır. Yürüyüş ve koşu gidilen yolla, hazırlık davranışın payıyla, ötekiler süreyle oynar.
## Kaynak resim sola bakar; sağa bakış ayna çevirmeyle. Ayak tabanı (0, 0).

const CLASH_FLASH := 0.75                    ## Parry parlaması; hasarınki tam beyazdan başlar
const FACE_SIZE := 96                        ## bare_face ve iron_face resimlerindeki bir yüz (tools/pack_domuz_anim.py)
const FACE_COLUMNS := 12
const FACE_RADIUS := 5.0                     ## Demir yüzün yarıçapı (birim)
const OPEN_FRAME := 0                        ## Darbe klibinin en açık karesi: baş geride. Ölümde bundan dağılır

@export var clips: SheetClips
@export var bare_death: Texture2D            ## Demiri kırıkken dağıldığı tek kare
@export var flash_time: float = 0.12
@export var run_dust_interval: float = 0.05
@export var halt_frames: Array[int] = [12, 13, 14, 15, 0]    ## Yürüyüşün duruşa en yakın kareleri: devriyede bunlarda durur

@export_group("Toz ve kül")
@export var hit_ash: DustBurst               ## Her isabette dökülen kül
@export var paw_dust: DustBurst              ## Hazırlıkta arkası yere çökerken, bir kez
@export var run_dust: DustBurst
@export var crash_dust: DustBurst
@export var breath_dust: DustBurst           ## Soluklanırken burnundan çıkan

var _state: Boar.State = Boar.State.IDLE
var _facing: float = -1.0
var _time: float = 0.0                       ## Bu hâlde geçen süre
var _walked: float = 0.0                     ## Bu hâlde gidilen yol
var _windup: float = 0.0                     ## Hazırlığın payı (0–1)
var _hurt_time: float = INF                  ## Darbe klibinin neresinde; INF: oynamıyor
var _reared: bool = false                    ## Sersemliği parry'den: önce şahlanır
var _dust_time: float = 0.0
var _face_at: Vector2                        ## Ekrandaki karenin demir yüzü, dünyada
var _hit_direction: float = 0.0
var _flash_tween: Tween
var _death_tween: Tween

@onready var body: Sprite2D = $Body
@onready var eye_glow: Sprite2D = $Body/EyeGlow
@onready var sparks: ParrySparks = $Sparks
@onready var shards: IronShards = $Shards
@onready var ash: PixelDust = $Ash
@onready var ash_dissolve: AshDissolve = $AshDissolve
@onready var _material: ShaderMaterial = body.material as ShaderMaterial
@onready var _crack: AudioStreamPlayer = $Crack
@onready var _debris: AudioStreamPlayer = $Debris
@onready var _sheet: Texture2D = body.texture
@onready var _layout: Vector2i = Vector2i(body.hframes, body.vframes)


func _ready() -> void:
	ash_dissolve.prepare(body, clips.first[&"hurt"] + OPEN_FRAME)
	_use_bare_sheet(true)
	ash_dissolve.prepare(body, 0)
	_use_bare_sheet(false)
	_refresh()


func face(direction: float) -> void:
	_facing = signf(direction)
	scale.x = -_facing


func eye_lit() -> bool:
	return eye_glow.visible


func show_state(state: Boar.State) -> void:
	_state = state
	_time = 0.0
	_windup = 0.0
	_walked = 0.0
	_hurt_time = INF
	_reared = false
	_refresh()


## Gidilen yol bacakları yürütür (artı: baktığı yöne)
func travel(distance: float) -> void:
	if _state != Boar.State.RUN or _launched():
		_walked += distance


## Ayakları duruşa denk gelene dek yürüyeceği yol, önce `ahead` kadar gitse; 0: orada durabilir
func way_to_halt(ahead: float = 0.0) -> float:
	if ahead == 0.0 and _state != Boar.State.BACK:
		return 0.0
	return ahead + clips.cycles[&"walk"].way_to(halt_frames, _walk_start() + (_walked if _state == Boar.State.BACK else 0.0) + ahead)


## Hazırlık payı 0 → 1
func paw(share: float) -> void:
	var windup := clips.timed[&"windup"]
	var sinks := windup.start_of(1) / windup.length()
	if _windup < sinks and share >= sinks:
		ash.emit_burst(paw_dust, _ahead(-18.0), -_facing)
	_windup = share
	_refresh()


func skid_dust(burst: DustBurst, direction: float, delta: float) -> void:
	if _dust_due(delta):
		ash.emit_burst(burst, _ahead(10.0), direction)


func crash(direction: float) -> void:
	ash.emit_burst(crash_dust, _ahead(22.0), -direction)
	Events.screen_shake_requested.emit(2.0, 0.12)


## Karşılandı: donma boyunca şahlanmış, demir yüzü kılıçta; donma bitince iner, sonra sersemler
func clash(rules: ParrySettings, glowing: bool) -> void:
	_material.set_shader_parameter(&"heat", 1.0 if glowing else 0.0)
	_reared = true
	_time = 0.0 if glowing else clips.timed[&"rear"].start_of(1)   # demiri kırılacaksa donmadan sonra yeniden şahlanır
	_show(clips.first[&"rear"])              # donarken _process kareyi değiştirmez
	ash.clear()
	if rules.enemy_flash > 0.0:
		_flash_frozen(rules.enemy_flash)


## Akkor demir yüz parçalanır; çıplak yüzüyle yeniden şahlanır, sonra sersemler
func shatter(feel: ParrySettings) -> void:
	_material.set_shader_parameter(&"heat", 0.0)
	_material.set_shader_parameter(&"broken", true)
	_time = 0.0
	_refresh()
	sparks.burst(_face_at, -_facing, feel)
	shards.burst(_face_at, FACE_RADIUS, -_facing, global_position.y)
	Events.screen_shake_requested.emit(feel.shake, feel.shake_time)
	_crack.play()
	_debris.play()


func mend_iron() -> void:
	_material.set_shader_parameter(&"heat", 0.0)
	_material.set_shader_parameter(&"broken", false)


## Hasar. Darbe klibi yalnız dururken: yürürken, koşarken, hazırlanırken bacaklar duruşunkine atlayıp dönerdi
func flash(direction: float) -> void:
	_hit_direction = direction
	_fade_flash()
	ash.emit_burst(hit_ash, global_position + Vector2(0.0, -16.0), direction)
	if _state == Boar.State.IDLE or _state == Boar.State.PANT:
		_hurt_time = 0.0
		_refresh()


## Ölürken görünen duruş: en açık kare
func corpse() -> Sprite2D:
	set_process(false)
	_set_flash(0.0)
	_show(clips.first[&"hurt"] + OPEN_FRAME)
	if _material.get_shader_parameter(&"broken"):
		_use_bare_sheet(true)
	return body


## Ölüm: küle dağılır. Dönen tween kül de sönünce biter
func dissolve() -> Tween:
	corpse()
	ash_dissolve.play(body, global_position.y, _hit_direction)
	_death_tween = create_tween()
	_death_tween.tween_interval(maxf(ash_dissolve.length(), shards.time_left()))
	return _death_tween


func restore() -> void:
	if _death_tween:
		_death_tween.kill()
	ash_dissolve.reset()
	_use_bare_sheet(false)
	shards.clear()
	_set_flash(0.0)
	set_process(true)
	show_state(_state)


func _process(delta: float) -> void:
	if delta <= 0.0 or Engine.time_scale == 0.0:
		return                               # duraksamada donar; başladığı karede delta henüz sıfır değildir
	var breaths := _breaths()
	_time += delta
	_hurt_time += delta
	match _state:
		Boar.State.RUN:
			if _dust_due(delta):
				ash.emit_burst(run_dust, _ahead(-16.0), -_facing)
		Boar.State.PANT:
			if _breaths() > breaths:
				ash.emit_burst(breath_dust, _ahead(24.0) + Vector2(0.0, -5.0), _facing)
	_refresh()


func _refresh() -> void:
	_show(_frame())


func _frame() -> int:
	if _hurt_time < clips.timed[&"hurt"].length():
		return clips.once(&"hurt", _hurt_time)
	match _state:
		Boar.State.BACK:                     # geri yürürken yol eksi: kareler tersten
			return clips.walked(&"walk", _walk_start() + _walked)
		Boar.State.PAW:
			return clips.once(&"windup", _windup * clips.timed[&"windup"].length())
		Boar.State.HOLD:
			return clips.once(&"hold", _time)
		Boar.State.RUN:
			return clips.walked(&"run", _walked) if _launched() else clips.once(&"launch", _time)
		Boar.State.SKID:
			return clips.once(&"skid", _time)
		Boar.State.PANT:
			return clips.looped(&"pant", _time)
		Boar.State.STAGGER:
			var rear := clips.timed[&"rear"].length() if _reared else 0.0
			return clips.once(&"rear", _time) if _time < rear else clips.looped(&"stun", _time - rear)
	return clips.looped(&"idle", _time)


## Yürüyüş duruşa en benzeyen kareden başlar
func _walk_start() -> float:
	var cycle := clips.cycles[&"walk"]
	return cycle.start_of(cycle.start_frame + 1) - 0.001


## Demiri kırık ölüm karesi tek başına bir resimdir; kül dağılması dokuyu olduğu gibi okur
func _use_bare_sheet(bare: bool) -> void:
	body.texture = bare_death if bare else _sheet
	body.frame = 0
	body.hframes = 1 if bare else _layout.x
	body.vframes = 1 if bare else _layout.y


func _show(frame: int) -> void:
	body.frame = frame
	var face := clips.faces[frame]
	_face_at = body.to_global(body.offset + face + Vector2.ONE * FACE_SIZE / 2.0)
	_material.set_shader_parameter(&"face_from", Vector2(frame % _layout.x, frame / _layout.x) * _sheet.get_size() / Vector2(_layout) + face)
	_material.set_shader_parameter(&"face_at", Vector2(frame % FACE_COLUMNS, frame / FACE_COLUMNS) * FACE_SIZE)
	eye_glow.visible = clips.eyes.has(frame)
	if eye_glow.visible:
		eye_glow.position = clips.eyes[frame]


func _launched() -> bool:
	return _time >= clips.timed[&"launch"].length()


func _breaths() -> int:
	return int(_time / clips.timed[&"pant"].length())


## Yerde, kökten baktığı yöne bu kadar ilerisi
func _ahead(distance: float) -> Vector2:
	return global_position + Vector2(_facing * distance, 0.0)


func _dust_due(delta: float) -> bool:
	_dust_time -= delta
	if _dust_time > 0.0:
		return false
	_dust_time = run_dust_interval
	return true


## Kısa, düz beyaz: duraksamada da söner (oyunun saati durur)
func _flash_frozen(duration: float) -> void:
	_set_flash(CLASH_FLASH)
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween().set_ignore_time_scale(true)
	_flash_tween.tween_interval(duration)
	_flash_tween.tween_callback(_set_flash.bind(0.0))


func _fade_flash() -> void:
	_set_flash(1.0)
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_method(_set_flash, 1.0, 0.0, flash_time)


func _set_flash(amount: float) -> void:
	_material.set_shader_parameter(&"overlay_amount", amount)
