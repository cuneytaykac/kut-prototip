class_name KormosVisual
extends Node2D
## Körmös'ün görünüşü: altı hâlden biri görünür, hepsi tek parça kareler.
##   Stance: boşta durma · Walk: yürüyüş · Settle: yürüyüşten duruşa geçiş · Attack: balta vuruşu · Hurt: darbe · Reel: parry tepkisi
## Yürüyüşü, vuruşu ve parry tepkisini davranış yürütür (gidilen yol, hamlenin süresi, kalan sersemlik); ötekiler kendi süresiyle oynar, hiçbir şeyi bekletmez.
## Kaynak resim sola bakar; sağa bakış ayna çevirmeyle.

const CLASH_FLASH := 0.75                    ## Parry parlamasının gücü; hasarınki tam beyazdan başlar

@export var walk_clip: WalkCycle
@export var settle_clip: TimedClip
@export var attack_clip: TimedClip
@export var idle_clip: TimedClip
@export var hurt_clip: TimedClip
@export var reel_clip: ReelClip
@export var step_poses: StepPoses            ## Diz boyu basamak; boşsa yoktur. KormosStats.step_height 0 ise de çıkmaz (eski bölüm)
@export var parry_reel: bool = false         ## Baltası karşılanınca savrulup çöker (Reel); kapalı (24 Aralık öncesi): en açık darbe karesinde donar
@export var idle_stagger: float = 0.9        ## Körmösler birlikte solumasın: her biri ilk karede en çok bu kadar, ayrı süre bekler (sn)
@export var walk_start_distance: float = 1.5 ## Bu kadar yol gitmeden adım görünmez: küçük düzeltmelerde resim titremesin
@export var finish_speed: float = 110.0      ## Adımın ortasında durunca kalan adım yerinde bu hızla biter (birim/sn)

@export_group("Balta")
@export var strike_frame: int = 6            ## İsabet karesi
@export var trail_lead: float = 0.0        ## İz isabetten bu kadar önce başlar. 0: balta yere indiği karede, gerisinde tam iz; erken başlarsa balta daha arkadayken önde görünür
@export var strike_dust: DustBurst           ## Balta saplanınca sıçrayan toprak
@export var axe_tip: float = 33.0            ## Saplanan ağzın kökten uzaklığı (birim)
@export var clash_frame: int = 1             ## Parry yiyince donan kare: balta önde, baş hizasında

@export var skid_interval: float = 0.05      ## Parry'den sonra geri savrulurken toz aralığı (sn)

@export_group("Vurulunca")
@export var flash_time: float = 0.12
@export var hit_ash: DustBurst               ## Her isabette küçük kül püskürmesi
@export var hit_ash_height: float = 24.0

@export_group("Ölüm")
@export var death_hold: float = 0.15         ## Çözülmeden önce en açık darbe karesinde kaldığı süre (sn)
@export var death_flash_time: float = 0.05   ## Son vuruşun parlaması kısa: kare okunsun. Çözülmenin ayarları AshDissolve düğümünde

var _walked: float = 0.0                     ## Durduğundan beri gidilen yol
var _travel: float = 0.0                     ## Yürüyüş döngüsündeki yer
var _settle_time: float = 0.0
var _finishing: bool = false                 ## Durdu, yarım adımını bitiriyor
var _swing_time: float = 0.0
var _idle_time: float = 0.0                  ## Eksiyken ilk kare durur
var _idle_delay: float = 0.0
var _hurt_time: float = 0.0
var _hurt_extra: float = 0.0                 ## Sersemleme klipten uzunsa artanı
var _flinch_left: float = 0.0                ## Artıysa hafif irkilme: yalnız ilk darbe karesi
var _reel_from: float = 0.0                  ## Artıysa parry tepkisi oynuyor: göründüğü anda sersemliğin kalanı
var _reel_left: float = 0.0
var _flinched_at: float = -1.0               ## Tepkide son irkilmenin anı; eksi: yok
var _skid_time: float = 0.0
var _clashing: bool = false                  ## Silahlar değdi, oyun duruyor; duraksama bitince darbeye geçer
var _flash_tween: Tween
var _death_tween: Tween
var _bear_tween: Tween
var _lean_tween: Tween
var _glint: AxeGlint                         ## Karşılık baltasının parlaması; ilk karşılıkta kurulur
var _fierce_eyes: ShaderMaterial             ## Kalkmış baltada vurulunca gözün parlak hâli
var _hit_direction: float = 0.0
var _halt_frames: Array[int] = []            ## Yürüyüşün, duruşa geçilebilen kareleri

var guard_figure: Node2D                     ## Savunma pozu (savunan Körmös; GuardLook kurar). Boşsa yok

static var _born: int = 0                    ## Doğan Körmös sayısı: solumaları ayırır

@onready var figure: Node2D = $Figure
@onready var stance: Node2D = $Figure/Stance
@onready var walk_figure: Node2D = $Figure/Walk
@onready var settle_figure: Node2D = $Figure/Settle
@onready var attack_figure: Node2D = $Figure/Attack
@onready var hurt_figure: Node2D = $Figure/Hurt
@onready var reel_figure: Node2D = $Figure/Reel
@onready var axe_trail: SwordTrail = $AxeTrail
@onready var ash: PixelDust = $Ash
@onready var ash_dissolve: AshDissolve = $AshDissolve
@onready var _hurt_body: Sprite2D = $Figure/Hurt/Body
@onready var _reel_body: Sprite2D = $Figure/Reel/Body
@onready var _material: ShaderMaterial = ($Figure/Stance/Body as Sprite2D).material as ShaderMaterial


func _ready() -> void:
	_halt_frames.assign(range(walk_clip.frame_count).filter(func(frame: int) -> bool: return settle_clip.entry_frames[frame] >= 0))
	_idle_delay = fposmod(_born * 0.618, 1.0) * idle_stagger
	_born += 1
	ash_dissolve.prepare(_hurt_body, hurt_clip.hold_frame)
	if parry_reel:
		ash_dissolve.prepare(_reel_body, reel_clip.flinch_frame())
	stand()


func face(direction: float) -> void:
	scale.x = -signf(direction)


func eyes_lit() -> bool:
	return attack_figure.visible and (attack_figure.get_node("EyeGlow") as Sprite2D).visible


func _process(delta: float) -> void:
	if _clashing:
		if Engine.time_scale == 0.0:
			return
		_clashing = false
		if _reel_from > 0.0:                 # duraksamanın son karesinde saat işlemiş olabilir: ilk kare yutulmasın
			_reel_from = _reel_left
			reel(_reel_left)
			_show(reel_figure)
		else:
			_show(hurt_figure)
	if walk_figure.visible and _finishing:
		_travel = fposmod(_travel + finish_speed * delta, walk_clip.distance)
		_set_frame(walk_figure, walk_clip.frame_at(_travel))
		_settle()
	if settle_figure.visible:
		_settle_time += delta
		var frame := settle_clip.frame_at(_settle_time)
		if frame < settle_clip.durations.size():
			_set_frame(settle_figure, frame)
		else:
			stand()
	elif hurt_figure.visible:
		_play_hurt(delta)
	elif stance.visible:
		_idle_time += delta
		_set_frame(stance, idle_clip.looped_frame_at(maxf(_idle_time, 0.0)))


## Her yürüyüş karesinde, gerçekten gidilen yolla çağrılır
func walk(distance: float) -> void:
	_walked += absf(distance)
	_finishing = false
	if walk_figure.visible:
		_travel = fposmod(_travel + distance, walk_clip.distance)
	elif _walked < walk_start_distance:
		return
	elif not settle_figure.visible:          # geçişin ortasından dönen kaldığı adımdan sürdürür
		_travel = walk_clip.start_of(walk_clip.start_frame) + 0.001  # yuvarlama önceki kareye düşürmesin
	_set_frame(walk_figure, walk_clip.frame_at(_travel))
	_show(walk_figure)


## Ayakları duruşa denk gelene dek yürüyeceği yol, önce `ahead` kadar gitse; 0: orada durabilir
func way_to_halt(ahead: float = 0.0) -> float:
	if walk_figure.visible or settle_figure.visible:
		return ahead + walk_clip.way_to(_halt_frames, _travel + ahead)
	return 0.0 if ahead == 0.0 else walk_start_distance + walk_clip.way_to(_halt_frames, walk_clip.start_of(walk_clip.start_frame))


func halt() -> void:
	_walked = 0.0
	if walk_figure.visible:
		_finishing = true
		_settle()


## Bulunduğu adıma en yakın geçiş karesinden duruşa iner; yakını yoksa adım sürer
func _settle() -> void:
	var entry := settle_clip.entry_frames[walk_clip.frame_at(_travel)]
	if entry < 0:
		return
	_settle_time = settle_clip.start_of(entry)
	_set_frame(settle_figure, entry)
	_show(settle_figure)


## Hamlenin başından beri geçen süreyle, her fizik karesinde çağrılır
func swing(time: float) -> void:
	var frame := mini(attack_clip.frame_at(time), attack_clip.durations.size() - 1)
	var before := _swing_time if attack_figure.visible else -1.0
	_swing_time = time
	_walked = 0.0
	_set_frame(attack_figure, frame)
	(attack_figure.get_node("EyeGlow") as Sprite2D).visible = frame < attack_clip.lit_frames
	_show(attack_figure)
	var impact := attack_clip.start_of(strike_frame) - TimedClip.TOLERANCE
	if before < impact - trail_lead and time >= impact - trail_lead:
		axe_trail.play(0, -1.0)              # bu düğüm zaten aynalı; iz de kaynak gibi sola bakar
	if before < impact and time >= impact:
		ash.emit_burst(strike_dust, global_position + Vector2(-scale.x * axe_tip, 0.0), 0.0)


## Basamağa sıçramadan önce çömelir. share: sürenin geçen payı
func crouch(share: float) -> void:
	_step(reel_figure, StepPoses.at(step_poses.crouch_frames, share))


func hop(rises: bool) -> void:
	_step(walk_figure, step_poses.rise_frame if rises else step_poses.fall_frame)


## Yere bastı: kül kalkar, dizleri bükülüp açılır
func tread(share: float) -> void:
	if not reel_figure.visible:
		ash.emit_burst(strike_dust, global_position, 0.0)
	_step(reel_figure, StepPoses.at(step_poses.land_frames, share))


func _step(pose: Node2D, frame: int) -> void:
	_walked = 0.0
	_finishing = false
	_set_frame(pose, frame)
	_show(pose)


## Ağır darbe. Klipten uzun sürerse artan süre en açık karede (hurt_clip.hold_frame) geçer
func stagger(duration: float) -> void:
	axe_trail.stop()
	_clashing = false
	_flinch_left = 0.0
	_reel_from = 0.0
	_hurt_time = 0.0
	_hurt_extra = maxf(duration - hurt_clip.length(), 0.0)
	_set_frame(hurt_figure, 0)
	_show(hurt_figure)


## Baltası karşılandı: duraksama boyunca silahlar değer, sonra tepki (parry_reel) ya da darbe klibi: balta geriye ve aşağı iner
func clash(duration: float, rules: ParrySettings) -> void:
	stagger(duration)
	if parry_reel and reel_clip.fits(duration):
		_reel_from = duration
		_reel_left = duration
		_flinched_at = -1.0
		_set_frame(reel_figure, 0)
	_set_frame(attack_figure, clash_frame)
	(attack_figure.get_node("EyeGlow") as Sprite2D).visible = false
	ash.clear()                              # geç karşılandıysa balta yere değip toprak sıçratmıştı
	_show(attack_figure)
	_clashing = true
	if rules.enemy_flash > 0.0:
		_flash_frozen(rules.enemy_flash)


## Parry sersemliğinde her fizik karesinde, kalan süreyle çağrılır
func reel(left: float) -> void:
	if _reel_from <= 0.0:
		return
	# Toparlanırken sert vuruş süreyi uzatabilir: doğrulan gövde yeniden çökmez, bulunduğu karede bekler
	_reel_left = minf(left, _reel_left)
	_set_frame(reel_figure, reel_clip.frame_at(_reel_from - _reel_left, _reel_left, _flinched_at))


## Parry sersemliğinde vuruldu. Tepki baştan başlamaz: döngüde kısa irkilir, savrulurken ve toparlanırken yalnız parlar
func jolt(left: float) -> void:
	if _reel_from <= 0.0:
		stagger(left)
	elif reel_clip.in_daze(_reel_from - _reel_left, _reel_left):
		_flinched_at = _reel_from - _reel_left
		reel(_reel_left)


## Kısa, düz beyaz: duraksamada da söner (oyunun saati durur)
func _flash_frozen(duration: float) -> void:
	_set_flash(CLASH_FLASH)
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween().set_ignore_time_scale(true)
	_flash_tween.tween_interval(duration)
	_flash_tween.tween_callback(_set_flash.bind(0.0))


## Geri savrulurken ayağından toz kaldırır
func skid(burst: DustBurst, direction: float, delta: float) -> void:
	_skid_time -= delta
	if _skid_time <= 0.0:
		_skid_time = skid_interval
		ash.emit_burst(burst, global_position, direction)


## Hafif darbe: yalnız dururken. Yürürken ve geçişte bacaklar duruşunkine atlayıp dönerdi; orada parlama yeter
func flinch(duration: float) -> void:
	if not stance.visible and not (hurt_figure.visible and _flinch_left > 0.0):
		return
	_flinch_left = duration
	_set_frame(hurt_figure, 0)
	_show(hurt_figure)


## Son kare, davranış stand() diyene dek kalır
func _play_hurt(delta: float) -> void:
	if _flinch_left > 0.0:
		_flinch_left -= delta
		if _flinch_left <= TimedClip.TOLERANCE:
			stand()
		return
	_hurt_time += delta
	_set_frame(hurt_figure, mini(hurt_clip.frame_held_at(_hurt_time, _hurt_extra), hurt_clip.durations.size() - 1))


## Boşta durma ilk karesinden başlar: o kare bütün hareketlerin bittiği duruştur
func stand() -> void:
	_walked = 0.0
	_flinch_left = 0.0
	_reel_from = 0.0
	_idle_time = -_idle_delay
	_set_frame(stance, 0)
	_show(stance)


## Savunma duruşu (GuardLook): kendi pozunda durur; stand() ile biter
func brace() -> void:
	axe_trail.stop()
	_flinch_left = 0.0
	_reel_from = 0.0
	_show(guard_figure)


## Gövde resimlerinin ortak boyası (parlama, renk)
func body_material() -> ShaderMaterial:
	return _material


func flash(direction: float) -> void:
	_hit_direction = direction
	_fade_flash(flash_time)
	ash.emit_burst(hit_ash, global_position + Vector2(0.0, -hit_ash_height), direction)


## Ölüm: geriye açılır, küle dönüp dağılır; parry'den çökmüşse çökük kalır. Dönen tween kül de sönünce biter
func dissolve() -> Tween:
	var body := corpse()
	_fade_flash(death_flash_time)
	_death_tween = create_tween()
	_death_tween.tween_interval(death_hold)
	_death_tween.tween_callback(func() -> void: ash_dissolve.play(body, global_position.y, _hit_direction))
	_death_tween.tween_interval(ash_dissolve.length())
	return _death_tween


## Ölürken görünen duruş
func corpse() -> Sprite2D:
	set_process(false)
	axe_trail.stop()
	var fallen := reel_figure.visible and _reel_body.frame in reel_clip.low_frames
	var pose := reel_figure if fallen else hurt_figure
	var body := _reel_body if fallen else _hurt_body
	_set_frame(pose, reel_clip.flinch_frame() if fallen else hurt_clip.hold_frame)
	_show(pose)
	return body


func restore() -> void:
	if _death_tween:
		_death_tween.kill()
	ash_dissolve.reset()
	set_process(true)
	_set_flash(0.0)
	stand()


## Kalkmış baltada vuruldu: gövdesi vuruşun yönünde sarsılıp döner, gözü bir an daha parlak yanar. Hamlesi sürer
func bear(direction: float, rules: ToughRules) -> void:
	var eyes := attack_figure.get_node("EyeGlow") as Sprite2D
	if _fierce_eyes == null:
		_fierce_eyes = _material.duplicate() as ShaderMaterial
		_fierce_eyes.set_shader_parameter(&"overlay_amount", 0.0)
	_fierce_eyes.set_shader_parameter(&"tint", Color(rules.eye_light, rules.eye_light, rules.eye_light))
	eyes.material = _fierce_eyes
	figure.position.x = direction * rules.shake * signf(scale.x)
	if _bear_tween:
		_bear_tween.kill()
	_bear_tween = create_tween()
	_bear_tween.tween_property(figure, "position:x", 0.0, rules.shake_time)
	_bear_tween.tween_callback(func() -> void: eyes.material = _material)


## Kalkan baltasının ağzı bir an parlar
func flare(look: AxeGlintLook) -> void:
	if _glint == null:
		_glint = AxeGlint.new()
		_glint.setup(attack_figure.get_node(^"Body") as Sprite2D)
		figure.add_child(_glint)
	_glint.flare(look)


## Gövdesi ayağının üstünde, baktığı yöne eğilir (radyan; eksi: geriye). 0: dik
func lean(amount: float, time: float) -> void:
	if _lean_tween:
		_lean_tween.kill()
	_lean_tween = create_tween()
	_lean_tween.tween_property(figure, ^"skew", -amount, time)


func _fade_flash(duration: float) -> void:
	_set_flash(1.0)
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_method(_set_flash, 1.0, 0.0, duration)


func _show(wanted: Node2D) -> void:
	for pose: Node2D in [stance, walk_figure, settle_figure, attack_figure, hurt_figure, reel_figure]:
		pose.visible = pose == wanted
	if guard_figure:
		guard_figure.visible = guard_figure == wanted


## Gövde ve göz ışığı sayfaları aynı düzendedir
func _set_frame(pose: Node2D, frame: int) -> void:
	for sprite: Sprite2D in pose.get_children():
		sprite.frame = frame


func _set_flash(amount: float) -> void:
	_material.set_shader_parameter(&"overlay_amount", amount)
