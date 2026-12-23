extends Node
## Tanıtım videosu için ana oyunu kendi kendine oynatır; girdiyi gerçek tuş olayı olarak verir, sonunda çıkar.
## Film kaydıyla çalıştırılır (--write-movie, --fixed-fps 60). Aynı tohumla her seferinde aynı oyunu oynar.
## Kullanıcının kaydına yazmaması için kullanıcı klasörünün yolunda SAFE_MARK geçmeli (APPDATA oraya gösterilir);
## geçmiyorsa oyunu hiç açmadan çıkar.

const SAFE_MARK := "kut_demo"
const GAME := "res://scenes/game.tscn"
const FPS := 60
const TIME_LIMIT := 70.0                 ## Bir yerde takılırsa kayıt sonsuza gitmesin (sn)
const STOP_DISTANCE := 5.0               ## Tuşu bırakınca kayılan yol
const STRIKE_RANGE := 30.0
const SHADE_RANGE := 42.0               ## Gölge dokununca yakıyor; ona biraz uzaktan vurulur
const FIGHT_X := 326.0                   ## 2. odada Körmös burada beklenir: üstü açık zemin

var game: GameWorld
var player: Player
var _elapsed: int = 0
var _hurts: int = 0


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	seed(7)
	_play.call_deferred()


func _process(_delta: float) -> void:
	_elapsed += 1
	if _elapsed > TIME_LIMIT * FPS:
		print("TAKILDI: süre doldu")
		get_tree().quit(1)


func _play() -> void:
	# Her kayıt aynı baştan başlasın; açılış diyaloğu görülmüş sayılır
	Meta.run_count = 0
	Meta.carried_sparks = 0
	Meta.flags = {"intro_seen": true}
	game = (load(GAME) as PackedScene).instantiate() as GameWorld
	add_child(game)
	player = game.player
	Events.player_health_changed.connect(_on_health_changed)
	print("pencere ", get_window().size, ", olcek ", get_window().get_final_transform().get_scale().x)
	await _show_movement()
	await _show_dash_and_combo()
	await _leave_room("oda gecisi")
	var killed := await _fight_kormos()
	await _cross_room()
	await _leave_room("ikinci oda gecisi")
	_stage("bitis")
	await _run_to(player.global_position.x + 30.0)
	await _wait(2.2)
	print("SONUC: %.1f sn, kormos %s, alinan darbe %d" % [_elapsed / float(FPS), "oldu" if killed else "YASIYOR", _hurts])
	get_tree().quit(0 if killed else 1)


func _on_health_changed(hp: int, max_hp: int) -> void:
	if hp < max_hp:
		_hurts += 1
		_stage("DARBE ALDI")


# ---------------- Sahneler ----------------

func _show_movement() -> void:
	_stage("bekleme")
	await _wait(2.8)
	_stage("kosu ve durus")
	await _run_to(112.0)
	await _wait(0.6)
	_stage("uzun ziplama")
	await _jump(0.42)
	await _wait(0.35)
	_stage("kisa ziplama")
	await _jump(0.05)
	await _wait(0.5)
	_stage("kosarak ziplama: basamaga cikis ve inis")
	_press(&"move_right")
	await _until(func() -> bool: return player.global_position.x > 119.0)
	await _jump(0.4)
	await _until(func() -> bool: return player.global_position.x > 207.0)
	await _jump(0.4)
	await _run_to(player.global_position.x + 22.0)
	await _wait(0.6)


func _show_dash_and_combo() -> void:
	_stage("yerde dash")
	await _tap(&"dash")
	await _wait(0.9)
	_stage("havada dash (sola)")
	_press(&"move_left")
	await _wait(0.1)
	_press(&"jump")
	await _until(func() -> bool: return not player.is_on_floor())
	await _until(func() -> bool: return player.velocity.y > -70.0)
	await _tap(&"dash")
	_release(&"jump")
	_release(&"move_left")
	await _until(player.is_on_floor)
	await _wait(0.6)
	_stage("uclu kombo (bosa)")
	await _hold(&"move_right", 0.1)
	await _wait(0.3)
	for i in 3:
		await _strike()
	await _wait(0.9)


func _leave_room(label: String) -> void:
	_stage(label)
	var before := game.current_index
	_press(&"move_right")
	await _until(func() -> bool: return game.current_index != before)
	_release(&"move_right")
	await _wait(0.9)


## Basamağı aşar, platformun altından açığa çıkar; Körmös'ün baltasını karşılar, vurup ağır vuruşla bitirir
func _fight_kormos() -> bool:
	_stage("basamak")
	await _run_and_jump(134.0, 0.12)
	await _run_to(FIGHT_X)
	_stage("dovus")
	var kormos := _first(Kormos) as Kormos
	await _parry_at(kormos, 0.5)
	await _wait(0.15)
	await _strike()
	await _heavy()
	_release_all()
	await _until(func() -> bool: return not is_instance_valid(kormos) or kormos.dead)
	_stage("kormos oldu")
	await _wait(1.2)
	return true


## Platformun altındaki gölgeyi keser, engellerin üstünden atlar, son düzlükte domuzu karşılar
func _cross_room() -> void:
	_stage("golge")
	var shade := _first(CorruptionShade) as CorruptionShade
	while is_instance_valid(shade) and not shade.dead:
		await _shade_step(shade)
	_release_all()
	await _wait(0.5)
	_stage("odayi gecis")
	await _run_and_jump(567.5, 0.12)                 # platformun altından çıkınca
	await _run_and_jump(612.0, 0.4)
	await _fight_boar()
	await _wait(0.7)


## İlk Q demir yüzünü kırar; kombo ve bir vuruş öldürür
func _fight_boar() -> void:
	_stage("domuz")
	var boar := _first(Boar) as Boar
	_press(&"move_right")
	await _until(func() -> bool: return boar.state == Boar.State.PAW)
	await _wait(0.2)
	_release(&"move_right")
	await _until(func() -> bool: return boar.state == Boar.State.RUN and boar.global_position.x - player.global_position.x < 60.0)
	_stage("parry")
	await _tap(&"parry")
	await _wait(0.1)
	await _until(func() -> bool: return not player.parry.frozen)
	while is_instance_valid(boar) and not boar.dead:
		await _strike()
	_release_all()
	_stage("domuz oldu")


# ---------------- Dövüş ----------------

## Tuş basılı kalır: aynı yöne art arda iki kısa basış dash sayılır. En çok 1 sn yürür.
func _walk_until(direction: StringName, arrived: Callable) -> void:
	_press(direction)
	for i in FPS:
		if arrived.call():
			break
		await _frames(1)
	_release(direction)


## Gölgeye dokunmadan, uzanabildiği yerden üçlü kombo; dibine girdiyse önce geri çekilir
func _shade_step(shade: CorruptionShade) -> void:
	var gap := shade.global_position.x - player.global_position.x
	var toward := &"move_right" if gap > 0.0 else &"move_left"
	var away := &"move_left" if gap > 0.0 else &"move_right"
	if absf(gap) < SHADE_RANGE - 12.0:
		await _walk_until(away, func() -> bool: return absf(shade.global_position.x - player.global_position.x) >= SHADE_RANGE - 4.0)
	elif absf(gap) > SHADE_RANGE:
		await _walk_until(toward, func() -> bool: return absf(shade.global_position.x - player.global_position.x) <= SHADE_RANGE - 4.0)
	elif signf(gap) != player.facing:
		await _hold(toward, 0.05)
	else:
		for i in 3:
			if is_instance_valid(shade) and not shade.dead:
				await _strike()


func _dash_toward(direction: StringName) -> void:
	_press(direction)
	await _tap(&"dash")
	await _until(func() -> bool: return player.state != Player.State.DASH)
	_release(direction)


func _first(type: Variant) -> Enemy:
	for item: Variant in game._room_enemies:     # ölenler listede silinmiş olarak kalır
		if is_instance_valid(item) and is_instance_of(item, type):
			return item as Enemy
	return null


## Bir vuruş: sonraki basış, toparlanmanın sonunda komboya bağlanacak anda biter
func _strike() -> void:
	await _tap(&"attack")
	for i in 20:                                     # basış önce yeni vuruşu başlatsın (önceki hâlâ toparlanıyor olabilir)
		if player.combat.is_attacking() and not player.combat.in_recovery():
			break
		await _frames(1)
	await _until(func() -> bool: return player.combat.in_recovery() or not player.combat.is_attacking())
	await _wait(0.05)


## Hamlenin `at` saniyesinde karşılar; baltanın inişi 0,6'da
func _parry_at(kormos: Kormos, at: float) -> void:
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE or kormos.state == Kormos.State.HOLD)
	await _until(func() -> bool: return kormos._swing_time() >= at)
	_stage("parry")
	await _tap(&"parry")
	await _wait(0.1)
	await _until(func() -> bool: return not player.parry.frozen)


## Basılı tutar: ilk vuruş beklemeden çıkar, ardından ağır vuruş iner
func _heavy() -> void:
	_press(&"attack")
	await _until(func() -> bool: return player.combat.move == PlayerCombat.Move.HEAVY and player.combat.phase == PlayerCombat.Phase.ACTIVE)
	await _until(func() -> bool: return player.combat.in_recovery() or not player.combat.is_attacking())
	_release(&"attack")


# ---------------- Girdi ----------------

func _press(action: StringName) -> void:
	_send(action, true)


func _release(action: StringName) -> void:
	_send(action, false)


func _release_all() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"dash", &"attack"]:
		_release(action)


## Eylemin ana tuşunu gerçek klavye olayı gibi gönderir
func _send(action: StringName, pressed: bool) -> void:
	if Input.is_action_pressed(action) == pressed:
		return
	var event := InputEventKey.new()
	event.physical_keycode = Settings.primary_key(action)
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap(action: StringName) -> void:
	await _hold(action, 0.05)


func _hold(action: StringName, seconds: float) -> void:
	_press(action)
	await _wait(seconds)
	_release(action)


func _run_to(x: float) -> void:
	var direction := signf(x - player.global_position.x)
	var action := &"move_right" if direction > 0.0 else &"move_left"
	_press(action)
	await _until(func() -> bool: return (x - player.global_position.x) * direction <= STOP_DISTANCE)
	_release(action)


## Sağa koşar, x'e varınca durmadan zıplar; inince de koşuyor olur
func _run_and_jump(x: float, hold: float) -> void:
	_press(&"move_right")
	await _until(func() -> bool: return player.global_position.x >= x)
	await _jump(hold)


## Zıplar ve yere inene kadar bekler; basılı tutma süresi yüksekliği belirler
func _jump(hold: float) -> void:
	_press(&"jump")
	await _wait(hold)
	_release(&"jump")
	await _until(player.is_on_floor)


# ---------------- Zaman ----------------

func _stage(label: String) -> void:
	print("%5.1f sn  %s  (oda %d, x %d)" % [_elapsed / float(FPS), label, game.current_index + 1, int(player.global_position.x)])


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _wait(seconds: float) -> void:
	await _frames(roundi(seconds * FPS))


func _until(condition: Callable) -> void:
	while not condition.call():
		await _frames(1)
