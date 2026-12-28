class_name KormosVisualYeni
extends KormosVisual
## Yeni baltalının görünüşü (DENEME). Hâllerin düzeni KormosVisual'ınki; farkları: kovalarken koşu klibi, savunma duruşu ve sekmenin
## itmesi, iki boy vuruş yeme, sendelemede tepki baştan başlamadan sarsılma, ayrı katman kıvılcımlar, seçilen ölüm klibi,
## fark etme anı ve ayrı katman turkuaz göz ışığı (devriyede karanlık, savaşta kısık, balta kalkınca tam).
## Kaynak karelerin seçimi ve sırası tools/pack_kormos_yeni.py'de.

const RUN_FROM := 50.0                        ## Bu hızın üstü (birim/sn) koşudur: devriye 28, kovalama 85
const WALK_UNDER := 40.0
const PIXEL := 0.125                          ## Sayfa pikseli (Figure ölçeği)
const PUSH_TIME := 0.2                        ## Sekme (.05) ve itme (.15); sonra karşılık baltasının kalkışı görünür
const BOUNCE_TIME := 0.05
const FORM_FRAMES := 5                        ## guard.png: 0-4 kuruluş, 5-14 duruş, 15 sekme, 16-21 itme
const HOLD_FRAMES := 10
const BOUNCE_FRAME := 15
const PUSH_FRAMES := 6
const FORM_TIME := 0.12
const HOLD_STEP := 0.1
const HOP_FRAMES := Vector2i(2, 13)           ## run.png'de iki ayağın havada olduğu kareler: basamaktan sıçrayış
const FX_TIME := {"light": 0.3, "heavy": 0.55, "parry": 0.5, "bounce": 0.36}

@export var run_clip: WalkCycle
@export var run_settle: TimedClip
@export var run_sheet: Texture2D
@export var run_frames: Vector2i = Vector2i(6, 4)
@export var walk_steps: PackedInt32Array = [10, 30]   ## Ayağın yere değdiği kareler
@export var run_steps: PackedInt32Array = [2, 14]

@export_group("Fark etme")                    ## .30 sn: AwarenessSettings.notice_time uzamaz, klip ona yayılır
@export var notice_clip: TimedClip
@export var notice_run_frame: int = 4         ## Sonra koşu bu kareden (videonun 189. karesi)

@export_group("Göz ışığı")
@export var eye_map: EyeGlowMap
@export_range(0.0, 1.0) var eye_dim: float = 0.6     ## Uyarı olmayan savaş hâlleri
@export var eye_on_time: float = 0.075        ## Fark etmenin bu anında yanar
@export var eye_rise_time: float = 0.06       ## Yanışın tama çıkışı
@export var eye_burst_time: float = 0.32      ## Yanarken ve balta kalkarken parlamanın süresi
@export var eye_fade_time: float = 0.3        ## Unutunca sönüş

@export_group("Ölüm klibi")                   ## death.png ve ölçüleri (tools/pack_kormos_yeni.py yazar)
@export var death_clip: TimedClip
@export var death_sheet: Texture2D
@export var death_frames: Vector2i = Vector2i(8, 6)
@export var death_offset: Vector2

@export_group("Kıvılcım")                     ## Köşeler sayfa hücresinin sol üstü, ayağa göre (tools/pack_kormos_yeni.py yazar)
@export var fx_light: Array[Texture2D] = []   ## İki yöne yatık iki hafif, sırayla
@export var fx_light_corners: PackedVector2Array = []
@export var fx_light_count: int = 7
@export var fx_heavy: Texture2D
@export var fx_heavy_corner: Vector2
@export var fx_heavy_count: int = 14
@export var fx_parry: Texture2D
@export var fx_parry_corner: Vector2
@export var fx_parry_count: int = 13
@export var fx_bounce: Texture2D
@export var fx_bounce_corner: Vector2
@export var fx_bounce_count: int = 11

signal stepped(running: bool)
signal dying(death: KormosYeniDeath)

var death: KormosYeniDeath                    ## Ölünce kurulur
var is_running: bool = false

var _owner: Kormos
var _walk_clip: WalkCycle
var _walk_settle: TimedClip
var _walk_sheet: Texture2D
var _walk_frames: Vector2i
var _guard_time: float = 0.0
var _push_left: float = 0.0
var _flare: AxeGlintLook                      ## İtme bitince parlayacak
var _heavy_time: float = 0.3
var _flung_left: float = 0.0                  ## Sendelerken ağır vuruşun savrulması
var _flung_length: float = 0.0
var _flinch_length: float = 0.12
var _light_next: int = 0
var _noticed_for: float = -1.0                ## Fark etme klibinin saniyesi; eksi: oynamıyor
var _after_notice: bool = false               ## Sıradaki koşu fark etmenin devamı
var _eye_level: float = 0.0
var _eye_burst: float = 0.0
var _eye_clock: float = -1.0                  ## Son yanıştan ya da uyarı başından beri; eksi: parlama yok
var _was_warning: bool = false

@onready var guard_pose: Node2D = $Figure/Guard
@onready var notice_pose: Node2D = $Figure/Notice
@onready var eye: Sprite2D = $Figure/Eye


func _ready() -> void:
	super()
	guard_figure = guard_pose
	_walk_clip = walk_clip
	_walk_settle = settle_clip
	var body := walk_figure.get_node(^"Body") as Sprite2D
	_walk_sheet = body.texture
	_walk_frames = Vector2i(body.hframes, body.vframes)
	eye.texture = eye_map.atlas
	eye.hframes = eye_map.columns
	eye.vframes = eye_map.rows


func watch(kormos: Kormos) -> void:
	_owner = kormos
	if kormos.guard:
		kormos.guard.bounced.connect(_on_bounced)
	if kormos.awareness:
		kormos.awareness.startled.connect(func() -> void: _noticed_for = 0.0)


func _process(delta: float) -> void:
	_move(delta)
	_light_eyes(delta)


func _move(delta: float) -> void:
	var free := _owner != null and not _owner.dead and _owner.state <= Kormos.State.WALK
	if _noticed_for >= 0.0:
		if free and _owner.awareness.state == EnemyAwareness.State.NOTICE:
			_noticed_for += delta
			var at := _noticed_for / maxf(_owner.stats.awareness.notice_time, 0.01) * notice_clip.length()
			_set_frame(notice_pose, mini(notice_clip.frame_at(at), notice_clip.durations.size() - 1))
			_show(notice_pose)
			return
		_noticed_for = -1.0
		_after_notice = true
		if notice_pose.visible and free and _owner.state != Kormos.State.WALK:
			stand()                                            # yürümeyecekse (dibinde) bekleme duruşu
	if free and _owner.guard and _owner.guard.in_stance():
		if not guard_pose.visible:
			_guard_time = 0.0
			brace()
		_guard_time += delta
		_push_left = 0.0
		_set_frame(guard_pose, _stance_frame())
		return
	if _push_left > 0.0:
		_push_left -= delta
		if free:                                           # karşılık kalkamadı: itip duruşa döner
			if _push_left > 0.0:
				_show_push()
			else:
				stand()
			return
	elif free and guard_pose.visible:
		stand()
	super._process(delta)


func _stance_frame() -> int:
	if _guard_time < FORM_TIME:
		return mini(int(_guard_time / FORM_TIME * FORM_FRAMES), FORM_FRAMES - 1)
	return FORM_FRAMES + int((_guard_time - FORM_TIME) / HOLD_STEP) % HOLD_FRAMES


func _show_push() -> void:
	var gone := PUSH_TIME - maxf(_push_left, 0.0)
	var frame := BOUNCE_FRAME
	if gone >= BOUNCE_TIME:
		frame = BOUNCE_FRAME + 1 + mini(int((gone - BOUNCE_TIME) / (PUSH_TIME - BOUNCE_TIME) * PUSH_FRAMES), PUSH_FRAMES - 1)
	for sprite: Sprite2D in guard_pose.get_children():
		sprite.frame = frame
	_show(guard_pose)


## Fark etme pozu da hâllerden biri: başkası görününce kalkar
func _show(wanted: Node2D) -> void:
	super(wanted)
	notice_pose.visible = wanted == notice_pose


# ---------------- Göz ışığı ----------------

## Yalnız uyarı (TAM) hâli: balta kalkıyor, donmada ya da sekmeden sonraki karşılıkta. Kısık göz uyarı sayılmaz
func eyes_lit() -> bool:
	if not figure.visible or _owner == null or _owner.dead:
		return false
	if guard_pose.visible:
		return _push_left > 0.0 and _owner.state == Kormos.State.RAISE
	return attack_figure.visible and _owner.state >= Kormos.State.RAISE and _owner.state <= Kormos.State.STRIKE \
			and (attack_figure.get_node(^"Body") as Sprite2D).frame < attack_clip.lit_frames


## Devriyede karanlık; fark edince yanar; savaşta kısık; uyarıda parlayıp tam; unutunca söner. Ölümü klip söndürür
func _light_eyes(delta: float) -> void:
	var warning := eyes_lit()
	var calm := _owner == null or _owner.awareness != null and _owner.awareness.state == EnemyAwareness.State.PATROL
	var since := _noticed_for - eye_on_time if _noticed_for >= 0.0 else -1.0
	if _noticed_for >= 0.0:                                    # parlama fark etme bittikten sonra da sürer
		_eye_clock = since if since >= 0.0 else -1.0
	elif warning and not _was_warning:
		_eye_clock = 0.0
	elif calm and not warning:
		_eye_clock = -1.0
	elif _eye_clock >= 0.0:
		_eye_clock += delta
	_was_warning = warning
	_eye_burst = maxf(1.0 - _eye_clock / eye_burst_time, 0.0) if _eye_clock >= 0.0 else 0.0
	# Yanış tama çıkar, parlama sönerken kısığa iner
	var share := lerpf(eye_dim, 1.0, minf(_eye_burst / maxf(1.0 - eye_rise_time / eye_burst_time, 0.01), 1.0))
	if _noticed_for >= 0.0:
		_eye_level = clampf(since / eye_rise_time, 0.0, 1.0) * share
	elif warning:
		_eye_level = 1.0
	elif calm:
		_eye_level = move_toward(_eye_level, 0.0, delta * eye_dim / eye_fade_time)
	else:
		_eye_level = share
	_place_eye(_eye_level, _eye_burst)


## Gözü görünen pozun o karesine oturtur; örtülü karede boş
func _place_eye(level: float, burst: float) -> void:
	var index := -1
	for pose: Array in [[stance, &"stance"], [settle_figure, &"stance"], [walk_figure, &"run" if is_running else &"walk"], [attack_figure, &"attack"],
			[hurt_figure, &"hurt"], [reel_figure, &"reel"], [guard_pose, &"guard"], [notice_pose, &"notice"]]:
		if (pose[0] as Node2D).visible:
			index = eye_map.cell(pose[1], (pose[0].get_node(^"Body") as Sprite2D).frame)
			break
	eye.visible = index >= 0 and level > 0.001
	if not eye.visible:
		return
	eye.frame = index
	eye.position = eye_map.places[index]
	var look := eye.material as ShaderMaterial
	look.set_shader_parameter(&"level", level)
	look.set_shader_parameter(&"burst", burst)


## Gözün şu anki gücü (0 karanlık); denetim okur
func eye_level() -> float:
	return float((eye.material as ShaderMaterial).get_shader_parameter(&"level")) if eye.visible else 0.0


## Kalkmış baltada vuruldu: gövde sarsılır, göz bir an daha parlar
func bear(direction: float, rules: ToughRules) -> void:
	super(direction, rules)
	_eye_clock = 0.0


func swing(time: float) -> void:
	if _push_left > 0.0:
		_walked = 0.0
		_show_push()
		return
	if _flare:
		var look := _flare
		_flare = null
		super(time)
		flare(look)
		return
	super(time)


func flare(look: AxeGlintLook) -> void:
	if _push_left > 0.0:
		_flare = look
		return
	_glint_on_blade()
	super(look)


## Parlama yalnız balta ağzında: gövde sayfasının değil, ağız sayfasının biçimi yanar
func _glint_on_blade() -> void:
	if _glint == null:
		_glint = AxeGlint.new()
		_glint.setup(attack_figure.get_node(^"Blade") as Sprite2D)
		figure.add_child(_glint)


func walk(distance: float) -> void:
	if distance != 0.0:
		var speed := absf(distance) / maxf(get_physics_process_delta_time(), 0.0001)
		if not is_running and speed > RUN_FROM:
			_set_running(true)
		elif is_running and speed < WALK_UNDER:
			_set_running(false)
		if _after_notice:                                  # fark etmeden sonra koşu, videodaki kareden ve beklemeden
			_after_notice = false
			if is_running and not walk_figure.visible:
				_walked = walk_start_distance
				_travel = walk_clip.start_of(notice_run_frame) + 0.001
				(walk_figure.get_node(^"Body") as Sprite2D).frame = notice_run_frame
				_show(walk_figure)
	super(distance)


## Yürüyüş düğümü iki klibi de gösterir: sayfa ve ölçüler değişir, adımın yeri korunur
func _set_running(on: bool) -> void:
	is_running = on
	var phase := fposmod(_travel, walk_clip.distance) / walk_clip.distance
	walk_clip = run_clip if on else _walk_clip
	settle_clip = run_settle if on else _walk_settle
	var body := walk_figure.get_node(^"Body") as Sprite2D
	var frames := run_frames if on else _walk_frames
	body.frame = 0
	body.texture = run_sheet if on else _walk_sheet
	body.hframes = frames.x
	body.vframes = frames.y
	_travel = phase * walk_clip.distance
	_halt_frames.assign(range(walk_clip.frame_count).filter(func(frame: int) -> bool: return settle_clip.entry_frames[frame] >= 0))


func crouch(_share: float) -> void:
	_step(stance, 0)


func hop(rises: bool) -> void:
	if not is_running:
		_set_running(true)
	_step(walk_figure, HOP_FRAMES.x if rises else HOP_FRAMES.y)


func tread(_share: float) -> void:
	if not stance.visible:
		ash.emit_burst(strike_dust, global_position, 0.0)
	_step(stance, 0)


# ---------------- Vuruş yeme ----------------

## Hafif: irkilme (0-1. kare). Yalnız dururken; yürürken parlama ve kıvılcım yeter. Fark ederken vurulan da irkilir
func flinch(duration: float) -> void:
	if notice_pose.visible:
		_noticed_for = -1.0
		stand()
	_flinch_length = duration
	super(duration)


## Ağır: savrulma, verilen süreye yayılır
func stagger(duration: float) -> void:
	super(duration)
	_heavy_time = duration
	_flung_left = 0.0
	_push_left = 0.0
	_flare = null
	_set_frame(hurt_figure, _heavy_frame(0.0))


func _play_hurt(delta: float) -> void:
	if _flung_left > 0.0:
		_flung_left -= delta
		_set_frame(hurt_figure, _heavy_frame(1.0 - maxf(_flung_left, 0.0) / _flung_length))
		if _flung_left <= TimedClip.TOLERANCE:
			_show(reel_figure)                             # sendeleme kaldığı yerden
		return
	if _flinch_left > 0.0:
		_flinch_left -= delta
		_set_frame(hurt_figure, 0 if _flinch_left > _flinch_length / 2.0 else 1)
		if _flinch_left <= TimedClip.TOLERANCE:
			stand()
		return
	_hurt_time += delta
	_set_frame(hurt_figure, _heavy_frame(_hurt_time / _heavy_time))


## hurt.png: iki hafif kareden sonra ağır savrulmanın kareleri
func _heavy_frame(share: float) -> int:
	var body := hurt_figure.get_node(^"Body") as Sprite2D
	var count := body.hframes * body.vframes - 2
	return 2 + mini(int(maxf(share, 0.0) * count), count - 1)


## Sendelerken hafif vuruş: tepki baştan başlamaz, gövde 1 birim sarsılır
func jolt(left: float) -> void:
	if _reel_from <= 0.0:
		super(left)
		return
	figure.position.x = _hit_direction * signf(scale.x)
	if _bear_tween:
		_bear_tween.kill()
	_bear_tween = create_tween()
	_bear_tween.tween_property(figure, "position:x", 0.0, 0.08)


func flung(duration: float) -> void:
	if _reel_from <= 0.0:
		return
	_flung_length = duration
	_flung_left = duration
	_flinch_left = 0.0
	_set_frame(hurt_figure, _heavy_frame(0.0))
	_show(hurt_figure)


## Savunması kırıldı: parry yemenin savrulması, verilen süre boyunca
func broken(duration: float) -> void:
	axe_trail.stop()
	_clashing = false
	_flinch_left = 0.0
	_flung_left = 0.0
	_push_left = 0.0
	_flare = null
	_reel_from = duration
	_reel_left = duration
	_flinched_at = -1.0
	_set_frame(reel_figure, 0)
	_show(reel_figure)


# ---------------- Kıvılcım ----------------

func struck(direction: float, strong: bool) -> void:
	if strong:
		_spark(fx_heavy, fx_heavy_count, fx_heavy_corner, -direction, FX_TIME["heavy"])
		return
	var i := _light_next % fx_light.size()
	_light_next += 1
	_spark(fx_light[i], fx_light_count, fx_light_corners[i], -direction, FX_TIME["light"])


func parry_burst() -> void:
	_spark(fx_parry, fx_parry_count, fx_parry_corner, -signf(scale.x), FX_TIME["parry"])


func _on_bounced(hit: HitData) -> void:
	_push_left = PUSH_TIME
	_spark(fx_bounce, fx_bounce_count, fx_bounce_corner, -hit.direction, FX_TIME["bounce"])
	var player := _owner.target()
	if player and _owner.guard.rules.hitstop > 0.0:
		player.fx.hitstop(_owner.guard.rules.hitstop)


## facing: kıvılcımın çıktığı yan (vuranın olduğu yan)
func _spark(sheet: Texture2D, count: int, corner: Vector2, facing: float, time: float) -> void:
	if sheet and _owner and _owner.get_parent():
		HitSpark.spawn(_owner.get_parent(), sheet, count, corner, _owner.global_position, -signf(facing), time, PIXEL)


# ---------------- Ölüm ----------------

## Hangi vuruşla ölürse ölsün aynı klip (KormosYeniDeath); gövde görünüşü o anda yerini ona bırakır
func dissolve() -> Tween:
	axe_trail.stop()
	set_process(false)
	figure.visible = false
	var look := _material.duplicate() as ShaderMaterial
	look.set_shader_parameter(&"overlay_amount", 0.0)       # son vuruşun beyazı klibe bulaşmasın: kıvılcımı klipte
	death = KormosYeniDeath.new()
	add_child(death)
	death.setup(death_clip, death_sheet, death_frames, death_offset, PIXEL, _owner.global_position, scale.x,
			_hit_direction if _hit_direction != 0.0 else scale.x, look, _owner.collision_mask)
	death.light(eye_map, eye.material as ShaderMaterial, eye_level())      # göz klipte söner
	dying.emit(death)
	_death_tween = create_tween()
	_death_tween.tween_interval(death.length())
	return _death_tween


func restore() -> void:
	if death:
		death.queue_free()
		death = null
	figure.visible = true
	super()


## Yürüyüş ve koşu sayfasında ayağın yere değdiği kare geçildiyse haber verir
func _set_frame(pose: Node2D, frame: int) -> void:
	if pose == walk_figure and _owner and _owner.state <= Kormos.State.WALK and not _owner.dead and _owner.is_on_floor():
		var before := (pose.get_node(^"Body") as Sprite2D).frame
		for contact: int in (run_steps if is_running else walk_steps):
			if before != frame and (contact - before + 1000 * walk_clip.frame_count) % walk_clip.frame_count in range(1, (frame - before + walk_clip.frame_count) % walk_clip.frame_count + 1):
				stepped.emit(is_running)
	super(pose, frame)
