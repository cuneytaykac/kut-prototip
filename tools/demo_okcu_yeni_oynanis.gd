extends Node
## Yeni Okçu'nun oynanış filmi: kesintisiz tek dövüş, oyunun kendi kamerası ve sesiyle (deneme odası). Oyuncu yalnız tuşlarla
## sürülür ve oyunun o anki durumuna bakar (okun varmasına kalan süre, baltanın inmesine kalan süre, uzaklık); ışınlama,
## can doldurma, sayı değiştirme yok. Gizlenen tek şey deneme tuşlarının yazısı ve öğretme levhaları (yalnız görüntü).
## tools/film_gizli.ps1 ile çekilir. OKCU_TOHUM ve OKCU_OYUN (cevap sırası) ile koşu değiştirilir. Sınıf adları yazılmaz.

const SAFE_MARK := "kut_demo"
const SCENE := "res://scenes/trial/okcu_yeni_trial.tscn"
const GROUND := 288.0
const PERCHES := [Vector2(320, 224), Vector2(640, 224)]   ## Odanın iki küçük basamağı (yarı eni 32)
const REACH := 27.0                      ## Bu kadar yaklaşınca vurur
const SHOT := { "jump": 0.27, "dash": 0.11, "parry": 0.08 }   ## Okun varmasına bu kadar kala
const AXE_PARRY := 0.11
const WEST := 420.0                      ## Körmös'le dövüş buraya çekilir: okçu peşinden yürür, batıdaki basamak atış mesafesine gelir

var _world
var _player
var _held: Dictionary = {}               ## tuş -> kalan kare (-1: bırakılana dek)
var _phase: String = "giris"
var _phase_at: int = 0
var _tick: int = 0
var _draws: Dictionary = {}              ## okçu -> kaçıncı germe
var _was: Dictionary = {}                ## okçu -> önceki durum
var _plan: Dictionary = {}               ## okçu -> bu okun cevabı
var _answers: Array = []
var _shots: int = 0
var _combo_wait: int = 0
var _last_hp: int = 0
var _enemy_hp: Dictionary = {}
var _still: int = 0
var _worst_still: int = 0
var _last_x: float = 0.0
var _off_screen: int = 0
var _perch: Vector2
var _done_at: int = 0
var _parries: int = 0                    ## Karşılanan balta
var _away: bool = false                  ## Bir düşman ekran dışında
var _back: float = 0.0                   ## Tırmanışta geri açılıyor (geldiği yön)
var _axes: Dictionary = {}               ## Körmös -> bu baltaya basıldı
var _dive: float = 0.0                   ## Basamaktan inilen yön
var _turns: int = 0                      ## Körmös'le biten karşılaşma
var _hitting: bool = false               ## Sıra oyuncuda
var _mark: int = 0                       ## Karşılaşma başında Körmös'ün canı
var _used: int = 0                       ## Sayılmış parry
var _turn_at: int = 0
var _leapt_at: int = 0


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _env(name: String, fallback: int) -> int:
	return int(OS.get_environment(name)) if OS.has_environment(name) else fallback


func _play() -> void:
	seed(_env("OKCU_TOHUM", 7))
	var orders := [["jump", "parry", "dash", "jump", "parry", "jump"], ["dash", "parry", "jump", "dash", "parry", "jump"],
			["jump", "parry", "jump", "parry", "take", "dash"], ["jump", "parry", "dash", "parry", "jump", "parry"]]
	_answers = orders[_env("OKCU_OYUN", 0) % orders.size()]
	reparent(get_tree().root)
	get_tree().current_scene = null
	get_tree().change_scene_to_file(SCENE)
	for i in 300:
		await get_tree().physics_frame
		if get_tree().current_scene != null and get_tree().current_scene.get("fight") != null:
			break
	_world = get_tree().current_scene
	_player = _world.player
	var hud = _world.get_node_or_null(^"HUDLayer/TrialSwitch")
	if hud:
		hud.visible = false
	var signs = _player.get_node_or_null(^"KeySigns")
	if signs:
		signs.visible = false
	_last_hp = _player.health.hp
	_last_x = _player.global_position.x
	while _tick < 60 * 60:
		_spy()
		_brain()
		_release()
		await get_tree().physics_frame
		_tick += 1
		_watch()
		if _done_at > 0 and _tick >= _done_at:
			break
		if _player.state == 5:                              # DEAD
			_note("oyuncu oldu")
			break
	for action in _held.keys():
		Input.action_release(action)
	print("SONUC sure %.1f sn | can %d | en uzun bekleme %.2f sn | ekran disi %.2f sn | bitti %s"
			% [_tick / 60.0, _player.health.hp, _worst_still / 60.0, _off_screen / 60.0, _phase])
	get_tree().quit()


# ---------------- Ölçüm ----------------

func _watch() -> void:
	if _player.health.hp < _last_hp:
		_note("oyuncu darbe aldi, can %d" % _player.health.hp)
	_last_hp = _player.health.hp
	var moved: bool = absf(_player.global_position.x - _last_x) > 0.05 or absf(_player.velocity.y) > 1.0 or _player.state != 0
	_last_x = _player.global_position.x
	_still = 0 if moved else _still + 1
	_worst_still = maxi(_worst_still, _still)
	var away := false
	var vp := get_viewport()
	var view: Rect2 = vp.get_canvas_transform().affine_inverse() * vp.get_visible_rect()     # oyunun kamerasının gösterdiği alan
	if _tick == 200:
		_note("gorunen genislik %.0f" % view.size.x)
	for e in _living():
		var at: float = e.global_position.x
		if _phase != "giris" and (at < view.position.x + 4.0 or at > view.end.x - 4.0):
			away = true
		var before: int = _enemy_hp.get(e, e.hp)
		if e.hp < before:
			_note("%s vuruldu, can %d" % [_kind(e), e.hp])
		_enemy_hp[e] = e.hp
	_off_screen += int(away)
	if away != _away:
		_away = away
		_note("ekran disi %s" % ["basladi" if away else "bitti"])


func _living() -> Array:
	var out := []
	if _world == null or _world.fight == null:
		return out
	for e in _world.fight.living():
		if is_instance_valid(e) and not e.dead:
			out.append(e)
	return out


func _kind(e) -> String:
	return "okcu" if e.get_script().get_global_name() == &"KormosArcher" else "kormos"


func _find(kind: String):
	for e in _living():
		if _kind(e) == kind:
			return e
	return null


func _note(what: String) -> void:
	print("OLAY %d %.1f %s" % [_tick, _tick / 60.0, what])


func _go(phase: String) -> void:
	_note("asama %s (oyuncu %.0f, %.0f)" % [phase, _player.global_position.x, _player.global_position.y])
	_phase = phase
	_phase_at = _tick


# ---------------- Tuşlar ----------------

func _press(action: StringName, frames: int) -> void:
	if not _held.has(action):
		Input.action_press(action)
	_held[action] = frames


func _drop(action: StringName) -> void:
	if _held.has(action):
		Input.action_release(action)
		_held.erase(action)


func _release() -> void:
	for action: StringName in _held.keys():
		if _held[action] > 0:
			_held[action] -= 1
		elif _held[action] == 0:
			_drop(action)


func _walk(side: float) -> void:
	_drop(&"move_left" if side >= 0.0 else &"move_right")
	if side != 0.0:
		_press(&"move_right" if side > 0.0 else &"move_left", -1)
	else:
		_drop(&"move_right")


# ---------------- Savunma ----------------

## Gelen oka ve baltaya cevap. true: bu karede savunma tuşu kullanıldı
func _defend() -> bool:
	for e in _living():
		var left: float = e.hit_in()
		if _kind(e) == "okcu":
			if e.state == 2 and _was.get(e, -1) != 2:
				_plan[e] = _answers[_shots % _answers.size()]
				_shots += 1
				if _phase == "tepede":
					_draws["ustte"] = _draws.get("ustte", 0) + 1
				_note("okcu geriyor (cevap %s, uzaklik %.0f, aci %.0f)" % [_plan[e], e.global_position.x - _player.global_position.x, rad_to_deg(e.aim.angle)])
			_was[e] = e.state
			var answer: String = _plan.get(e, "")
			if answer == "dash" and _phase == "tepede":          # basamakta atılırsa aşağı düşer
				answer = "parry"
			if answer == "" or answer == "take" or left > SHOT[answer]:
				continue
			_plan[e] = ""
			var side := signf(e.global_position.x - _player.global_position.x)
			if answer == "parry":
				_walk(side)
				_press(&"parry", 2)
			elif answer == "dash":
				_walk(side)
				_press(&"dash", 2)
			else:
				_walk(side)
				_press(&"jump", 14)
			_note("cevap: %s (kalan %.2f)" % [answer, left])
			return true
		elif left > AXE_PARRY + 0.04:                     # yeni savuruş (karşılık baltası kısa olur)
			_axes[e] = false
		elif left <= AXE_PARRY and e.global_position.distance_to(_player.global_position) < 56.0 and not _axes.get(e, false):
			_axes[e] = true
			_walk(signf(e.global_position.x - _player.global_position.x))
			_press(&"parry", 2)
			_parries += 1
			_note("balta parry (kalan %.2f)" % left)
			return true
	return false


# ---------------- Saldırı ----------------

## Hedefe yürür, yakınsa vurur. keep: ok beklerken bile durmaz
func _attack(target) -> void:
	var dx: float = target.global_position.x - _player.global_position.x
	var dy: float = target.global_position.y - _player.global_position.y
	_combo_wait = maxi(_combo_wait - 1, 0)
	if absf(dx) > REACH or absf(dy) > 30.0:
		_walk(signf(dx))
		return
	if _player.facing != signf(dx) and dx != 0.0:
		_walk(signf(dx))
		return
	_walk(0.0)
	if _combo_wait == 0:
		_press(&"attack", 3)
		_combo_wait = 15


func _spy() -> void:
	if _env("OKCU_IZ", 0) == 1 and _tick % 30 == 0:
		var lines := "IZ %d %s oyuncu %.0f,%.0f hiz %.0f,%.0f zemin %s durum %d tus %s" % [_tick, _phase, _player.global_position.x,
				_player.global_position.y, _player.velocity.x, _player.velocity.y, _player.is_on_floor(), _player.state, _held.keys()]
		for e in _living():
			lines += " | %s %.0f,%.0f d%d" % [_kind(e), e.global_position.x, e.global_position.y, e.state]
		print(lines)


func _brain() -> void:
	var archer = _find("okcu")
	var kormos = _find("kormos")
	if _phase != "giris" and _defend():
		return
	match _phase:
		"giris":                                          # koşarak gir
			_walk(1.0)
			if archer != null and (archer.state == 2 or absf(archer.global_position.x - _player.global_position.x) < 190.0):
				_go("ilk oklar")
				_defend()
		"ilk oklar":                                      # okları karşıla, yürüyerek yaklaş
			if archer == null:
				return
			var dx: float = archer.global_position.x - _player.global_position.x
			if _shots >= 4 and archer.state != 2 and archer.state != 3:
				_go("yaklas")
				return
			if absf(dx) > 120.0:
				_walk(signf(dx))
			elif absf(dx) < 80.0:
				_walk(-signf(dx))
			else:                                         # menzil içinde yerinde durmaz: ileri geri
				_walk(signf(dx) if (_tick / 22) % 2 == 0 else -signf(dx))
		"yaklas":                                         # bir vuruş, okçu savrulsun
			if archer == null:
				_go("ikinci dalga bekle")
				return
			if archer.hp < _enemy_hp.get(archer, 99) or (archer.state == 5):
				_go("savruldu")
				return
			_attack(archer)
		"savruldu":
			_walk(-1.0 if _tick - _phase_at < 10 else 0.0)
			if _tick - _phase_at > 16:
				_go("bitir")
		"bitir":
			if archer == null:
				_go("ikinci dalga bekle")
				return
			_attack(archer)
		"ikinci dalga bekle":
			_combo_wait = 0
			if kormos != null and archer != null:
				_go("kormos")
				return
			var x: float = _player.global_position.x           # doğacakları yerin solunda oyalanır: dibinde belirmesinler
			_walk(signf(450.0 - x) if absf(450.0 - x) > 40.0 else (1.0 if (_tick / 20) % 2 == 0 else -1.0))
		"kormos":
			if _turn_at < _phase_at:
				_turn_at = _phase_at
			if kormos == null:
				_perch = PERCHES[0]
				if archer != null:
					var best := -INF
					for spot: Vector2 in PERCHES:           # okçuya yaklaşık 180 birim: ekranda kalır, ok platforma takılmadan yukarı çıkar
						var score := -absf(absf(spot.x - archer.global_position.x) - 180.0)
						if score > best:
							best = score
							_perch = spot
				_go("basamaga")
				return
			_duel(kormos)
		"basamaga":
			_climb()
		"tepede":                                         # okçu yukarı atsın; beklerken kenarda oynar
			if archer == null:
				_go("son")
				return
			var side := signf(archer.global_position.x - _player.global_position.x)
			var off: float = _player.global_position.x - _perch.x
			if _player.global_position.y > _perch.y + 8.0:
				_go("in")
				return
			var answered: bool = _plan.get(archer, "") == "" and archer.state != 2 and archer.state != 3
			if (_draws.get("ustte", 0) >= 2 and answered and absf(archer.global_position.x - _perch.x) < 185.0) or _tick - _phase_at > 330:
				_go("in")
				return
			_walk(side if off * side < 4.0 else -side)
		"in":                                             # basamağın kenarından okçunun üstüne atlar, aşağı vuruşla iner
			if archer == null:
				_go("son")
				return
			var dx: float = archer.global_position.x - _player.global_position.x
			var on_perch: bool = _player.is_on_floor() and _player.global_position.y < GROUND - 20.0
			if on_perch:
				if _dive == 0.0:
					_dive = signf(dx) if absf(dx) > 8.0 else 1.0
				var edge: float = _perch.x + _dive * 26.0
				if (edge - _player.global_position.x) * _dive > 3.0:
					_walk(_dive)
				elif not _held.has(&"jump"):
					_walk(_dive)
					_press(&"jump", 20)
					_leapt_at = _tick
				return
			if _player.is_on_floor() and _player.global_position.y > GROUND - 4.0:
				_draws["inis"] = _shots
				_go("son ok")
				return
			var clear: bool = absf(_player.global_position.x - _perch.x) > 36.0 or _player.global_position.y > _perch.y + 10.0
			_walk(_dive if not clear else signf(dx))
			if _player.state == 6:                            # PLUNGE
				return
			if clear and absf(dx) < 30.0 and _player.global_position.y < archer.global_position.y - 24.0:
				_press(&"move_down", 8)
				_press(&"attack", 3)
				_note("yukaridan asagi vurus (yukseklik %.0f)" % (archer.global_position.y - _player.global_position.y))
			elif absf(dx) > 75.0 and _tick - _leapt_at >= 16 and not _draws.has("dalis"):
				_draws["dalis"] = 1
				_press(&"dash", 2)                            # yetmiyorsa havada atılır
		"son ok":                                         # okçu bir ok daha atsın; karşılayıp bitirir
			if archer == null:
				_go("son")
				return
			var away: float = archer.global_position.x - _player.global_position.x
			if (_shots > _draws.get("inis", _shots) and _plan.get(archer, "") == "" and archer.state != 2 and archer.state != 3) or _tick - _phase_at > 200:
				_go("son vurus")
				return
			if absf(away) > 110.0:
				_walk(signf(away))
			elif absf(away) < 70.0:
				_walk(-signf(away))
			else:
				_walk(signf(away) if (_tick / 20) % 2 == 0 else -signf(away))
		"son vurus":
			if archer == null:
				_go("son")
				return
			_attack(archer)
		"son":
			_walk(-1.0 if _tick - _phase_at < 45 else 0.0)
			if _done_at == 0:
				_done_at = _tick + 80


## Körmös'le karşılaşma: baltasını karşıla (ya da sersemlemesini bekle), iki vur, geri açıl. Boş beklemez: ileri geri oynar
func _duel(kormos) -> void:
	var gap: float = kormos.global_position.x - _player.global_position.x
	if _hitting:
		if _turns < 4 and kormos.hp <= _mark - 10:       # ilk dört karşılaşmada tek vuruş, sonra bitirir
			_hitting = false
			_turns += 1
			_used = _parries
			_turn_at = _tick
			_note("karsilasma %d bitti" % _turns)
			return
		_attack(kormos)
		return
	if _tick - _turn_at > 40 and (_parries > _used or kormos.state == 7 or _tick - _turn_at > 200):
		_hitting = true
		_mark = kormos.hp
		return
	var x: float = _player.global_position.x
	var side := signf(gap)
	var archer = _find("okcu")
	if side > 0.0 and x > WEST and absf(gap) < 150.0 and (archer == null or archer.global_position.x - x < 175.0):
		_walk(-1.0)                                       # batıya çekilir
	elif absf(gap) > 42.0:
		_walk(side)
	elif absf(gap) < 30.0 or _tick - _turn_at < 18:
		_walk(-side)
	elif _player.facing != side:
		_walk(side)
	else:
		_walk(0.0)


## Basamağa çıkış: yanından gelip köşenin az gerisinde zıplar, kenara tutunur
func _climb() -> void:
	var x: float = _player.global_position.x
	if _player.is_on_floor() and _player.global_position.y < _perch.y + 4.0:
		_go("tepede")
		return
	if _tick - _phase_at > 330:
		_go("son vurus")
		return
	if _player.state == 7 or not _player.is_on_floor():       # CLIMB ya da havada: aynı yöne bas
		return
	var toward := 1.0 if x < _perch.x else -1.0
	var edge: float = _perch.x - toward * 32.0
	var room := (edge - x) * toward                           # köşeye kalan yol; eksi: basamağın altında
	if room < 9.0 and not _held.has(&"jump"):
		_back = toward
	if _back != 0.0:                                          # geri açılıp yeniden gelir
		_walk(-_back)
		if room > 45.0:
			_back = 0.0
		return
	_walk(toward)
	if room < 20.0 and not _held.has(&"jump"):
		_press(&"jump", 20)
