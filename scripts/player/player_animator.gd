class_name PlayerAnimator
extends Node
## Oyuncunun durumuna ve hızına bakıp PlayerVisual'a hangi hareketi oynatacağını söyler.
## Oyuncuyu yalnız okur; hareket hiçbir zaman girdiyi ya da durumu bekletmez.
## Yatıştırmanın kendi hareketi henüz yok: en yakın duruş gösterilir.

const ATTACK_CLIPS: Array[StringName] = [&"attack_1", &"attack_2", &"attack_3"]
const RECOVERY_CLIPS: Array[StringName] = [&"attack_1_rec", &"attack_2_rec", &"attack_3_rec"]
const HIT_FRAMES: Array[int] = [2, 3, 2]     ## Vuruş alanı açıldığında görünmesi gereken kare
const AIR_HIT_FRAME := 2                     ## Havada vuruş: alan açıldığında görünmesi gereken kare
const HEAVY_HIT_FRAME := 2                   ## Ağır vuruş: alan açıldığında görünmesi gereken kare
const HEAVY_WINDUP := 0.35                   ## Hazırlık klibinin süresi; hazırlığın göründüğü süreye sığdırılır
const HURT_FALL_SPEED := 240.0               ## Darbe savrulmasının en hızlı inişi (düz zeminde ~190); aşılırsa düşme duruşu
const PLUNGE_DIVE_FRAME := 3                 ## Aşağı vuruş: iniş boyunca tutulan kare
const PLUNGE_WINDUP := 0.19                  ## Ondan önceki karelerin klipteki süresi; asılı kalma süresine sığdırılır

const WALL_CATCH := &"wall_catch"            ## Duvarı yakalayış: kol uzanır, yumruk kapanır, dizler yükü alır
const WALL_HOLD := &"wall_hold"              ## Asılı duruş, nefesli döngü
const WALL_KICK := &"wall_kick"              ## Kopuş: sıkışır, bacaklar açılır, ayrılır
const CATCH_SLIDE_FRAME := 3                 ## Aşağı kayarken tutulan kare: dizler kırık, kol gergin
const KICK_FREE_FRAME := 4                   ## Kopuşta ayakların duvardan ayrıldığı ilk kare
const KICK_RISE_FRAME := 3                   ## Kopuştan sonra yükseliş buradan sürer: önlük ve kuşak savrulmuş

const RUN_RISE_FRAME := 3                    ## Koşudan zıplayış buradan: açık kollar tek karede toplanmasın

const EMBER_LAYER := &"ember"

const PARRY_CLIP := &"attack_2_rec"          ## Parry duruşu: 2. vuruşun bitişi, kılıç baş üstünde yatay
const PARRY_GUARD_FRAME := 2
const PARRY_PASS_FRAME := 1                  ## Duruşa girerken ve çıkarken: kılıç önde yukarıda

@export var player: Player
@export var visual: PlayerVisual
@export var brake: RunBrake                   ## Dönüşün ve duruşun freni

@export_group("Koşu")
@export var run_min_speed: float = 8.0       ## Bunun altında koşu oynamaz (birim/sn)
@export var run_release_time: float = 0.05   ## Yön değiştirirken hız sıfırdan geçince beklemeye dönmesin

@export_group("Zıplama")
@export var land_min_fall_speed: float = 150.0 ## Daha yavaş inişte çömelme gösterilmez
@export var land_rate: float = 1.6             ## İnişin oynatma hızı (kaynakta 410 ms)

@export_group("Yürürken ağır vuruş hazırlığı")  ## Eski basılı tutma kuralında kullanılmaz
@export var walk_windup_time: float = 0.05     ## Hazırlık duruşu yalnız bu son sürede görünür (sn): ayakları kıpırdamaz, uzarsa kayar
@export var charge_glow: float = 1.6           ## Hazırlık yürürken başlayınca göğüsteki Kor bu kadar kızışır (0: hiç); gövde boyanmaz
@export var charge_glow_time: float = 0.3      ## Sönme süresi (sn)

@export_group("Geçici duruşlar")
@export var down_frame: int = 2              ## Ölünce tutulan iniş karesi (en alçak duruş)

var _braking: float = -1.0       ## Frenin süresi; eksi: frenlemiyor
var _easing: float = 0.0         ## Frenin ara duruşuna kalan
var _brake_clip: StringName      ## Frenin son gösterdiği: başka klip çıktıysa fren bitmiştir
var _close_frame: int = -1
var _closing: float = 0.0        ## Koşudan çıkışın ara karesine kalan; koşu göründükçe dolar
var _was_airborne: bool = false
var _landing: bool = false       ## İniş hareketi oynuyor (koşu, zıplama ya da başka durum hemen keser)
var _fall_speed: float = 0.0
var _slow_time: float = 0.0
var _walk_charge: bool = false   ## Hazırlık yürürken başladı, parlaması verildi
var _windup_rate: float = 1.0
var _kicks: int = 0              ## Görülen son kopuş
var _leap_kicks: int = 0


func _process(delta: float) -> void:
	visual.set_facing(player.facing)
	var on_floor := player.is_on_floor()
	var landed := on_floor and _was_airborne
	_was_airborne = not on_floor
	_walk_charge = _walk_charge and player.combat.is_charging()
	if not on_floor:
		_fall_speed = player.velocity.y
	# Havada vuruş sürerken yere indiyse hava duruşu kesilir (vuruş kodda sürer)
	var air_strike_landed := on_floor and player.state == Player.State.ATTACK and player.combat.move == PlayerCombat.Move.AIR
	var ground_move := player.state == Player.State.MOVE or air_strike_landed
	_landing = _landing and on_floor and ground_move
	var climbing := player.state == Player.State.CLIMB and _has_clip(&"ledge_climb")
	var kicked := player.wall_hold != null and player.wall_hold.kicks != _kicks
	if kicked:
		_kicks = player.wall_hold.kicks
	visual.position = _offset(climbing)
	if climbing:
		visual.play(&"ledge_climb")
	elif player.state == Player.State.WALL:
		_show_wall()
	elif player.state == Player.State.DASH:
		visual.play(&"dash")  # tek kare; havada da yerde de aynı
	elif player.state == Player.State.LEAP:
		_show_leap()
	elif player.state == Player.State.PLUNGE and _has_clip(&"plunge"):
		visual.play(&"plunge", PLUNGE_WINDUP / player.plunge.hang_time)
		if player.plunge.diving:
			visual.skip_to(PLUNGE_DIVE_FRAME)
	elif _shows_parry(on_floor):
		visual.hold(PARRY_CLIP, PARRY_GUARD_FRAME if player.parry.pose() == PlayerParry.Pose.GUARD else PARRY_PASS_FRAME)
	elif player.combat.is_charging() and player.state in [Player.State.MOVE, Player.State.ATTACK] and _has_clip(&"heavy_windup"):
		_show_windup(delta, landed)
	elif player.combat.recoil_left > 0.0 and player.combat.recoil_index >= 0 and ground_move and on_floor:
		_show_recoil()
	elif player.state == Player.State.ATTACK and not air_strike_landed:
		_show_attack()
	elif player.state == Player.State.HURT and _has_clip(&"hurt"):
		visual.play(&"hurt")
	elif player.state == Player.State.DEAD and _has_clip(&"death") and (on_floor or visual.clip.clip_name == &"death"):
		visual.play(&"death")  # havada ölen önce düşer, yere değince yığılır
	elif not on_floor and (kicked or visual.clip.clip_name == WALL_KICK and not visual.is_finished()):
		visual.play(WALL_KICK)
		if kicked and player.wall_hold.is_far:
			visual.skip_to(KICK_FREE_FRAME)
	elif not on_floor and visual.clip.clip_name == &"hurt" and player.velocity.y >= 0.0 and player.velocity.y <= HURT_FALL_SPEED:
		pass  # savrulma bitene kadar darbenin son karesi durur
	elif not on_floor and player.velocity.y < 0.0:
		var from := visual.clip.clip_name
		visual.play(&"jump_rise")
		if from == WALL_KICK:
			visual.skip_to(KICK_RISE_FRAME)
		elif from == visual.run_clip():
			visual.skip_to(RUN_RISE_FRAME)
	elif not on_floor:
		if not _closes_arms(brake.fall_close, delta):
			visual.play(&"jump_fall")
	elif player.state == Player.State.DEAD:
		visual.hold(&"jump_land", down_frame)
	elif ground_move:
		_show_ground_move(delta, landed)
	else:
		visual.hold(&"idle", 0)  # kendi hareketi gelene kadar duruşun tek karesi


## Çizimin gövdeden kayması: çıkışta klibin kökü varış noktasında, tutunurken el duvarda durur
func _offset(climbing: bool) -> Vector2:
	if climbing:
		return player.climb.visual_position() - player.global_position
	return player.wall_hold.visual_offset() if player.wall_hold else Vector2.ZERO


## Yakalar, asılır; aşağı kayarken yük altındaki kare durur, kayma bitince oradan toparlanır
func _show_wall() -> void:
	var shown := visual.clip.clip_name
	if player.velocity.y > 0.0:
		visual.hold(WALL_CATCH, CATCH_SLIDE_FRAME)
	elif shown == WALL_HOLD or shown == WALL_CATCH and visual.is_finished():
		visual.play(WALL_HOLD)
	else:
		visual.play(WALL_CATCH)


## Sıçrama nesnesi: atılırken nesnenin kendi kopuş hareketi, o yoksa dash duruşu; sonra boşa düşüş, düşmana kılıcı aşağıda iniş
func _show_leap() -> void:
	var own := player.leap.clip != &"" and _has_clip(player.leap.clip)
	if own and player.leap.kicks != _leap_kicks:
		visual.hold(player.leap.clip, 0)         # art arda iki nesnede hareket baştan başlar
	_leap_kicks = player.leap.kicks
	if player.leap.is_bursting():
		visual.play(player.leap.clip if own else &"dash")
	elif player.leap.strikes() and _has_clip(&"plunge"):
		visual.play(&"plunge")
		visual.skip_to(PLUNGE_DIVE_FRAME)
	elif not own or visual.is_finished():
		visual.play(&"jump_fall")


## Dönüş karesi yürüyüşü bekletmez
func _shows_parry(on_floor: bool) -> bool:
	var pose := player.parry.pose()
	if pose == PlayerParry.Pose.NONE or player.state != Player.State.MOVE or not on_floor:
		return false
	return pose != PlayerParry.Pose.RELEASE or Input.get_axis("move_left", "move_right") == 0.0


## Klip süreleri player_combo.tres ile aynı; aşama yine de koddan okunur ki hareket isabetten geri kalmasın
## Vuruşu geri çevrildi (savunan Körmös): isabet karesinden geriye doğru birkaç kare
func _show_recoil() -> void:
	var combat := player.combat
	var step := mini(combat.recoil_index, ATTACK_CLIPS.size() - 1)
	var back := 1 + int((1.0 - combat.recoil_left / combat.recoil_time) * combat.recoil_frames)
	visual.hold(ATTACK_CLIPS[step], maxi(HIT_FRAMES[step] - mini(back, combat.recoil_frames), 0))


func _show_attack() -> void:
	var combat := player.combat
	if combat.move == PlayerCombat.Move.SLAM:
		visual.play(&"plunge_land" if _has_clip(&"plunge_land") else &"jump_land")
		return
	if combat.move == PlayerCombat.Move.AIR and _has_clip(&"air_attack"):
		visual.play(&"air_attack")
		if combat.phase == PlayerCombat.Phase.ACTIVE:
			visual.skip_to(AIR_HIT_FRAME)
		return
	if combat.move == PlayerCombat.Move.HEAVY and _has_clip(&"heavy"):
		visual.play(&"heavy_rec" if combat.in_recovery() else &"heavy")
		if combat.phase == PlayerCombat.Phase.ACTIVE:
			visual.skip_to(HEAVY_HIT_FRAME)
		return
	if player.chain.is_gliding():
		visual.play(&"dash")  # kombo zinciri: dash'ten sokulurken dash duruşu sürer, ayak kaymaz
		return
	var step := mini(combat._index, ATTACK_CLIPS.size() - 1)
	if combat.in_recovery():
		visual.play(RECOVERY_CLIPS[step])
		return
	visual.play(ATTACK_CLIPS[step])
	if combat.phase == PlayerCombat.Phase.ACTIVE:
		visual.skip_to(HIT_FRAMES[step])


## Dururken hazırlık hemen başlar. Yürürken koşu sürer, hazırlık sona kalır. Bir kez başlayınca kalan süreye sığar, geri dönmez
func _show_windup(delta: float, landed: bool) -> void:
	var speed := absf(player.velocity.x)
	var pushing := Input.get_axis("move_left", "move_right") != 0.0 and not player.is_on_wall()
	if visual.clip.clip_name != &"heavy_windup":
		if (pushing or speed > run_min_speed) and player.combat.charge_left() > walk_windup_time:
			if not _walk_charge:
				_walk_charge = true
				visual.heat_layer(EMBER_LAYER, charge_glow, charge_glow_time)
			if speed > run_min_speed:        # ilk karede daha hızlanmamıştır: araya bekleme duruşu girmesin
				_show_ground_move(delta, landed)
			return
		if _closes_arms(brake.heavy_close, delta):
			return
		_windup_rate = HEAVY_WINDUP / maxf(player.combat.charge_left(), delta)
	visual.play(&"heavy_windup", _windup_rate)


## Koşudan çıkarken bir an koşunun kolu kapalı karesi durur; süresi yeni hareketin içinden gider. Sürüyorsa true
func _closes_arms(frames: PackedInt32Array, delta: float) -> bool:
	if visual.clip.clip_name != visual.run_clip() or _closing <= TimedClip.TOLERANCE:
		return false
	if _closing == brake.close_time:
		_close_frame = frames[visual.frame] if visual.frame < frames.size() else -1
	if _close_frame < 0:
		return false
	_closing -= delta
	visual.hold(visual.run_clip(), _close_frame)
	return true


func is_closing() -> bool:
	return visual.clip.clip_name == visual.run_clip() and _closing < brake.close_time


## Klip henüz paketlenmediyse eski en yakın hareket gösterilir
func _has_clip(clip_name: StringName) -> bool:
	return visual.sprites.clips.any(func(clip: CharacterClip) -> bool: return clip.clip_name == clip_name)


func _show_ground_move(delta: float, landed: bool) -> void:
	_closing = brake.close_time
	if _show_brake(delta):
		return
	var speed := absf(player.velocity.x)
	_slow_time = 0.0 if speed > run_min_speed else _slow_time + delta
	var shown := visual.clip.clip_name
	var was_running := shown == visual.run_clip() or shown == &"run_start"
	if _runs_out_of(shown):
		visual.play_at_speed(visual.run_clip(), speed)
		return
	if speed > run_min_speed or (was_running and _slow_time < run_release_time):
		_landing = false
		# Bekleyişten kalkış: iki kare sonra koşu başlar (hız zaten artıyor, hareket beklemez)
		if shown == &"idle" or shown == &"run_stop" or (shown == &"run_start" and not visual.is_finished()):
			visual.play(&"run_start")
		else:
			visual.play_at_speed(visual.run_clip(), speed)
			if shown == &"run_start":
				visual.skip_to(brake.run_frame)
		return
	if landed and _fall_speed >= land_min_fall_speed:
		_landing = true
	elif _landing and visual.is_finished():
		_landing = false
	if _landing:
		visual.play(&"jump_land", land_rate)
	elif shown == &"plunge_land" and not visual.is_finished():
		visual.play(&"plunge_land")  # çarpış, duran oyuncuda sonuna kadar oynar
	elif (shown == &"plunge_land" and _has_clip(&"plunge_rec")) or (shown == &"plunge_rec" and not visual.is_finished()):
		visual.play(&"plunge_rec")   # ayağa kalkış; yalnız görsel, her hareket her karede keser
	elif was_running or (shown == &"run_stop" and not visual.is_finished()):
		visual.play(&"run_stop")
	else:
		visual.play(&"idle")


## Vuruşun toparlanışı yön tuşu basılıyken bitti: araya bekleyiş ve kalkış girmeden koşunun ona yakın karesine (FootPlant.entry_from)
func _runs_out_of(shown: StringName) -> bool:
	return visual.plant != null and visual.plant.entry_from.has(shown) and Input.get_axis("move_left", "move_right") != 0.0 and not player.is_on_wall()


## Dönerken eski yöne bakarak kayar, hız bitince yeni yöne iter; tuş bırakılınca çömelip doğrulur. Fren gösterdiyse true
func _show_brake(delta: float) -> bool:
	var shown := visual.clip.clip_name
	if shown != _brake_clip:
		_braking = -1.0
	var running := _braking < 0.0 and (shown == visual.run_clip() or shown == &"run_start")
	if running:
		_easing = brake.ease_time
	var speed := player.velocity.x
	var key := Input.get_axis("move_left", "move_right")
	if (running or _braking >= 0.0) and key * speed < 0.0 and absf(speed) > run_min_speed:
		_braking = 0.0
		visual.set_facing(-key)
		_hold_brake(delta, brake.skid_frame)
		return true
	if _braking < 0.0 and not (running and key == 0.0 and not player.is_on_wall()):
		return false
	if key != 0.0:
		_braking = -1.0
		visual.play(&"run_start")
		visual.skip_to(brake.push_frame)
		return true
	_braking = maxf(_braking, 0.0) + delta
	if _braking >= brake.stop_time:
		_braking = -1.0
		visual.play(&"idle")
	else:
		_hold_brake(delta, brake.skid_frame if _braking < brake.ease_time + brake.skid_time else brake.rise_frame)
	return true


func _hold_brake(delta: float, frame: int) -> void:
	if _easing > 0.0:
		visual.hold(brake.ease_clip, brake.ease_frame)
	else:
		visual.hold(brake.clip, frame)
	_easing -= delta
	_brake_clip = visual.clip.clip_name


func is_braking() -> bool:
	return _braking >= 0.0 and visual.clip.clip_name == _brake_clip
