extends "res://tools/demo_kormos.gd"
## Tam 10 saniyelik oynanış (600 kare): koşu, asılıp çıkma, iki Körmös. Çalıştırma koşulu demo_gameplay.gd ile aynı.
## StepLow yalnız burada çıkarılır: alçak, Körmös altından geçemez.
## Canlar ve hasarlar oyundaki gibidir; girdinin sırası SECOND_X ile birlikte ayarlıdır.

const LENGTH := 600                              ## Kare
const RUN_X := -52.0
const FIRST_X := 222.0
const SECOND_X := 340.0
const JUMP_AT := 0.28                            ## İkincinin hamlesinin bu anında zıplanır: balta inerken tepede olur


func _process(delta: float) -> void:
	super(delta)
	if _elapsed == LENGTH:
		print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
		get_tree().quit()


func _play() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and node is not Kormos) or node is TrainingDummy or node.name == &"StepLow":
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	player.position.x = RUN_X
	var first := room.get_node("Kormos") as Kormos
	var second := room.get_node("Kormos2") as Kormos
	first.position.x = FIRST_X
	second.position.x = SECOND_X
	add_child(room)
	Events.player_health_changed.connect(_on_health_changed)
	for kormos: Kormos in [first, second]:
		kormos.respawns = false
		kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("    %s %s x %d can %d" % [kormos.name, Kormos.State.keys()[s], kormos.position.x, kormos.hp]))
	_stage("kosu")
	await _leap(&"move_right", THIN_FACE, 36.0)
	await _until(func() -> bool: return player.state == Player.State.CLIMB)
	_stage("tutundu")
	_release(&"jump")
	await _until(func() -> bool: return player.state != Player.State.CLIMB)
	_stage("ustte, kosarak iner")
	await _until(func() -> bool: return not player.is_on_floor())
	await _until(player.is_on_floor)
	_stage("yerde")
	await _until(func() -> bool: return first.global_position.x - player.global_position.x < 40.0)
	_release(&"move_right")
	await _until(func() -> bool: return first.state == Kormos.State.HOLD)
	await _wait(0.05)
	_stage("dash ile arkaya")
	await _dash_toward(&"move_right")
	await _hold(&"move_left", 0.06)
	await _close_in(first)
	_stage("tam kombo, ucuncunun tusunu birakmaz: agir vurusla bitirir")
	for i in 2:
		await _strike()
	await _heavy()
	_stage("ikincinin hamlesi")
	await _until(func() -> bool: return second.state == Kormos.State.RAISE and second._swing_time() >= JUMP_AT)
	_stage("ziplar")
	_press(&"jump")
	await _wait(0.1)
	await _hold(&"move_right", 0.16)                 # çakış ona yetişsin
	await _until(func() -> bool: return second.state == Kormos.State.STUCK)
	_stage("yere cakis")
	_press(&"move_down")
	await _tap(&"attack")
	_release(&"move_down")
	_release(&"jump")
	await _until(player.is_on_floor)
	_stage("indi, can %d" % second.hp)
	await _until(func() -> bool: return player.state == Player.State.MOVE)
	await _close_in(second)
	while second.state != Kormos.State.HOLD and second.hp > 2:
		await _strike()
	await _until(func() -> bool: return second.state == Kormos.State.HOLD)
	await _wait(0.03)
	_stage("yeniden arkaya")
	await _dash_toward(&"move_right")
	await _hold(&"move_left", 0.06)
	await _close_in(second)
	_stage("son agir vurus")
	await _heavy()
	_release_all()
	_stage("bitti")


## Vuruş erişiminde ve yüzü dönükse yön tuşuna basmaz: aynı yöne iki kısa basış dash sayılır
func _close_in(kormos: Kormos) -> void:
	var gap := kormos.global_position.x - player.global_position.x
	if absf(gap) > STRIKE_RANGE or signf(gap) != player.facing:
		await super(kormos)
