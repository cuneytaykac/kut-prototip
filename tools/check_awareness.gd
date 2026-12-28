extends "res://tools/check_steppe_fight.gd"
## Düşmanların farkındalığı, pencere açmaz. Önce tablo: her düşman, oyuncunun her yerinde ne yapıyor (beklenen, CELLS'te yazılı;
## yeni düşman gelince sütunu eklenir). Sonra fark etme ânı, haber, unutma, devriye, yaklaşma ve kaç vuruşta öldükleri.
## godot --headless --fixed-fps 60 --path . res://tools/check_awareness.tscn

const KORMOS := "Kormos"
const ARCHER := "Okcu"
const BOAR := "Domuz"
const CHIEF := "Bas Kormos"                  ## Elit: Körmös gibi görür ve gezinir; farkı dövüşünde (check_chief)
const AXE_NEW := "Yeni Baltali"              ## Deneme odasındaki yeni baltalı: Körmös gibi görür ve gezinir (check_kormos_yeni)
const SCENES: Dictionary[String, String] = {
	KORMOS: "res://scenes/kormos.tscn",
	ARCHER: "res://scenes/okcu_yeni.tscn",
	BOAR: "res://scenes/boar.tscn",
	CHIEF: "res://scenes/kormos_chief.tscn",
	AXE_NEW: "res://scenes/kormos_yeni.tscn",
}
const SPOT := 500.0                          ## Düşmanın yeri; oyuncu solunda, önünde
const EDGE_GAP: Dictionary[String, float] = {KORMOS: 18.0, ARCHER: 12.0, BOAR: 26.0, CHIEF: 18.0, AXE_NEW: 18.0} ## Devriyede kenara en çok bu kadar yaklaşır
const APART := 18.0                          ## Gövdelerin eni: gezinen iki düşman birbirine girmez
const WATCH := 4.0                           ## Her hücre bu kadar izlenir (sn)

## Ne yapmalı
const PATROLS := "gormez"                    ## Fark etmez, devriyesi sürer
const STRIKES := "saldirir"                  ## Fark eder, hamleye başlar
const PACES := "gezinir"                     ## Fark eder, ulaşamaz: heykel gibi durmaz, boşa vurmaz
const HOLDS := "bekler"                      ## Fark eder, basamağının kenarına gelip bekler; düşmez, boşa vurmaz
const DROPS := "iner, saldirir"              ## Diz boyu basamak: iner, inerken vurmaz; basınca da hemen vurmaz
const KNEE_DEEP := 32.0

## Ad, oyuncunun düşmana göre yeri (eksi x: önü, eksi y: yukarı), arada ne var, Körmös / Okçu / Domuz / Baş Körmös / yeni baltalı
const CELLS: Array[Array] = [
	["onde, uzakta", Vector2(-280, 0), "", [PATROLS, PATROLS, PATROLS, PATROLS, PATROLS]],
	["onde, menzilde", Vector2(-150, 0), "", [STRIKES, STRIKES, STRIKES, STRIKES, STRIKES]],
	["onde, dibinde", Vector2(-34, 0), "", [STRIKES, STRIKES, STRIKES, STRIKES, STRIKES]],
	["arkada 50", Vector2(50, 0), "", [STRIKES, STRIKES, STRIKES, STRIKES, STRIKES]],
	["arkada 120", Vector2(120, 0), "", [PATROLS, PATROLS, PATROLS, PATROLS, PATROLS]],
	["ustte 64", Vector2(-120, -64), "", [PACES, STRIKES, PACES, PACES, PACES]],
	["ustte 96", Vector2(-150, -96), "", [PACES, STRIKES, PACES, PACES, PACES]],
	["ustte 128", Vector2(-150, -128), "", [PACES, STRIKES, PATROLS, PACES, PACES]],
	["altta 32, dibinde", Vector2(-30, 32), "", [DROPS, STRIKES, PATROLS, DROPS, DROPS]],
	["diz boyu cukurda", Vector2(-80, 32), "cukur", [DROPS, STRIKES, STRIKES, DROPS, DROPS]],
	["altta 48", Vector2(-80, 48), "", [HOLDS, STRIKES, PACES, HOLDS, HOLDS]],
	["altta 64", Vector2(-130, 64), "", [HOLDS, STRIKES, PACES, HOLDS, HOLDS]],
	["altta 96", Vector2(-150, 96), "", [HOLDS, STRIKES, PACES, HOLDS, HOLDS]],
	["altta 128", Vector2(-150, 128), "", [PATROLS, STRIKES, PATROLS, PATROLS, PATROLS]],
	["duvar ardinda", Vector2(-100, 0), "duvar", [PATROLS, PATROLS, PATROLS, PATROLS, PATROLS]],
	["duvar ardinda, dibinde", Vector2(-50, 0), "duvar", [PATROLS, PATROLS, PATROLS, PATROLS, PATROLS]],
	["perde ardinda", Vector2(-60, 0), "perde", [PATROLS, PATROLS, PATROLS, PATROLS, PATROLS]],
	["basamagin altinda, tepesinde", Vector2(-40, -64), "basamak", [PATROLS, PATROLS, PATROLS, PATROLS, PATROLS]],
]


## Bir hücrede görülen
class Seen:
	var noticed := -1.0                      ## Fark ettiği an (sn); -1: hiç
	var fought := -1.0
	var struck := -1.0                       ## İlk hamlesi
	var walked := 0.0
	var stood := 0.0                         ## Fark ettikten sonra en uzun duruşu
	var dropped := 0.0                       ## Zemininden en çok ne kadar indi
	var landed := -1.0                       ## İndiği yere bastığı an
	var faced := false                       ## Sonunda oyuncuya bakıyor
	var hits := 0                            ## Oyuncunun yediği darbe


var made: Array[Node] = []
var table: Dictionary[String, Array] = {}


func _run() -> void:
	seed(1)                                  # zar hep aynı: kalan satır tekrarlanabilsin
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	await _flat_room()
	for cell: Array in CELLS:
		for i in SCENES.size():
			await _check_cell(cell[0], cell[1], cell[2], SCENES.keys()[i], cell[3][i])
	for kind: String in SCENES:
		await _check_hanging(kind)
	for kind: String in SCENES:
		await _check_wall_hold(kind)
	for kind: String in SCENES:
		await _check_flying(kind)
	for kind: String in SCENES:
		await _check_run_past(kind)
	for kind: String in SCENES:
		await _check_lost(kind)
	_print_table()
	await _check_notice()
	await _check_archer_eye()
	await _check_call()
	await _check_wake()
	await _check_wave_knows()
	await _check_curtain_room()
	await _check_ranks_ignore()
	await _check_patrol()
	await _check_boar_patrol()
	await _check_pair_below()
	await _check_follow_below()
	_check_pacing_rule()
	await _check_blows()
	await _check_slams()
	_check_main_untouched()
	_finish()


# ---------------- Sahne ----------------

## Düz odada tek düşman, oyundaki gibi kurulur (ayar, güç, sıra); yüzü sola, oyuncu çok uzakta. Devriyesi durdurulur: yönü belli olsun
func _stage(kinds: Array[String], spots: PackedVector2Array) -> Array[Enemy]:
	_release_keys()
	for thing: Variant in made:
		if is_instance_valid(thing):
			(thing as Node).queue_free()
	made.clear()
	var wave := FightWave.new()
	var scenes: Array[PackedScene] = []
	for kind: String in kinds:
		scenes.append(load(SCENES[kind]) as PackedScene)
	wave.enemies = scenes
	wave.spots = spots
	world.fights[FLAT].waves = [wave] as Array[FightWave]
	player.health.fill()
	player.combat.end(false)
	player.state = Player.State.MOVE
	world.load_room(world.loader.levels.size() - 1)
	await _until(func() -> bool: return _living().size() == kinds.size(), 10)
	for enemy: Enemy in _living():
		_turn(enemy, -1.0)
	return _living()


## Yüzünü çevirir, orada tutar
func _turn(enemy: Enemy, side: float) -> void:
	enemy.awareness.look = side
	enemy.awareness._patrol.side = side
	enemy.awareness._patrol._resting = 1000.0
	enemy.call(&"_face", side)


func _release_keys() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"dash", &"attack", &"parry"]:
		Input.action_release(action)


func _block(rect: Rect2, one_way: bool = false) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.one_way_collision = one_way
	body.position = rect.get_center()
	body.add_child(shape)
	world._room.add_child(body)
	made.append(body)


func _curtain(x: float) -> void:
	var wall := CrackedWall.new()
	wall.look = world.loader.room_looks[FLAT]
	wall.position = Vector2(x, FLOOR)
	world._room.add_child(wall)
	made.append(wall)


## Düşman yerinde, oyuncu ona göre `off` kadar ötede; aradaki engel. Düşmanı döndürür
func _set_scene(kind: String, off: Vector2, between: String) -> Enemy:
	var spot := Vector2(SPOT, FLOOR)
	if off.y > 0.0:                          # yukarıdaki düşman, basamağının kenarında
		spot.y = FLOOR - off.y
	var enemy := (await _stage([kind], [spot]))[0]
	if off.y > 0.0:
		_block(Rect2(SPOT - EDGE_GAP[kind], spot.y, 160.0, off.y))
		enemy.position = spot
	var at := spot + off
	if off.y < 0.0:
		_block(Rect2(at.x - (60.0 if between == "basamak" else 16.0), at.y, 120.0 if between == "basamak" else 32.0, 8.0), true)
	match between:
		"duvar":
			_block(Rect2(SPOT + off.x / 2.0 - 8.0, FLOOR - 80.0, 16.0, 80.0))
		"perde":
			_curtain(SPOT + off.x / 2.0)
		"cukur":
			_block(Rect2(at.x - 200.0, spot.y, 160.0, off.y))
	await _frames(2)
	if off.y > 0.0:
		enemy.position = spot
		_turn(enemy, -1.0)
	player.place_at(at)
	return enemy


## `time` saniye izler. Oyuncunun canı hep dolar
func _watch(enemy: Enemy, time: float = WATCH) -> Seen:
	var seen := Seen.new()
	var from := enemy.position
	var still := 0.0
	for i in roundi(time * 60.0):
		await _frames(1)
		if not is_instance_valid(enemy) or enemy.dead:
			break
		var now := (i + 1) / 60.0
		var state := enemy.awareness.state
		if seen.noticed < 0.0 and state in [EnemyAwareness.State.NOTICE, EnemyAwareness.State.FIGHT]:
			seen.noticed = now
		if seen.fought < 0.0 and state == EnemyAwareness.State.FIGHT:
			seen.fought = now
		if seen.struck < 0.0 and enemy.hit_in() < INF:
			seen.struck = now
		var step := absf(enemy.get_position_delta().x)
		seen.walked += step
		still = still + 1.0 / 60.0 if step < 0.05 and seen.fought >= 0.0 else 0.0
		seen.stood = maxf(seen.stood, still)
		seen.dropped = maxf(seen.dropped, enemy.position.y - from.y)
		if seen.landed < 0.0 and enemy.position.y - from.y > 1.0 and enemy.is_on_floor():
			seen.landed = now
		if player.health.hp < player.health.max_hp:
			seen.hits += 1
			player.health.fill()
	if is_instance_valid(enemy):
		seen.faced = float(enemy.get(&"facing")) == signf(player.global_position.x - enemy.global_position.x)
	return seen


# ---------------- Tablo ----------------

func _check_cell(title: String, off: Vector2, between: String, kind: String, wanted: String) -> void:
	var enemy := await _set_scene(kind, off, between)
	var place := player.global_position
	var seen := await _watch(enemy)
	var moved := player.global_position.distance_to(place)
	_judge(title, kind, wanted, seen)
	if off.y != 0.0 and moved > 4.0 and seen.hits == 0:
		_check("    oyuncu yerinde kaldi", false, moved)
	if kind == ARCHER and wanted == STRIKES:
		_check("  oku vurur", seen.hits > 0, seen.hits)


## Basamağa asılıp çıkarken: üstündeki görür
func _check_hanging(kind: String) -> void:
	var top := FLOOR - 64.0
	var enemy := (await _stage([kind], [Vector2(SPOT, FLOOR)]))[0]
	_block(Rect2(SPOT - 90.0, top, 240.0, 64.0))
	enemy.position = Vector2(SPOT, top)
	await _frames(2)
	enemy.position = Vector2(SPOT, top)
	_turn(enemy, -1.0)
	player.place_at(Vector2(SPOT - 98.0, top - 200.0))
	await _frames(8)
	player.place_at(Vector2(SPOT - 98.0, top + 26.0))
	Input.action_press(&"move_right")
	var hung := await _until(func() -> bool: return player.state == Player.State.CLIMB, 20)
	Input.action_release(&"move_right")
	var climbing := 0
	var seen_at := -1
	while player.state == Player.State.CLIMB and climbing < 60:
		climbing += 1
		seen_at = climbing if seen_at < 0 and enemy.awareness.state != EnemyAwareness.State.PATROL else seen_at
		await _frames(1)
	var seen := await _watch(enemy, 3.0)
	_check("%s: asilip cikani cikarken gorur" % kind, hung and seen_at > 0, "%d kare asili, %d. karede" % [climbing, seen_at])
	_judge("asilip cikinca", kind, STRIKES, seen)


## Duvara tek elle tutunan: altındaki gezinir, vurmaz; Okçu vurur
func _check_wall_hold(kind: String) -> void:
	var enemy := (await _stage([kind], [Vector2(SPOT, FLOOR)]))[0]
	_block(Rect2(SPOT - 160.0, FLOOR - 600.0, 16.0, 600.0))
	await _frames(2)
	player.place_at(Vector2(SPOT - 136.0, FLOOR - 70.0))
	Input.action_press(&"move_left")
	await _until(func() -> bool: return player.state == Player.State.WALL, 20)
	Input.action_release(&"move_left")
	var height := FLOOR - player.global_position.y
	var held := player.state == Player.State.WALL
	enemy.position.x = SPOT
	var seen := await _watch(enemy, 3.0)
	_check("%s: oyuncu duvarda, ayagi %.0f yukarida" % [kind, height], held and (player.state == Player.State.WALL or kind == ARCHER), FLOOR - player.global_position.y)
	_judge("duvara tutunan", kind, STRIKES if kind == ARCHER else PACES, seen)
	if kind == ARCHER:
		_check("  oku vurur", seen.hits > 0, seen.hits)


## Taştan uçarken
func _check_flying(kind: String) -> void:
	var enemy := (await _stage([kind], [Vector2(SPOT, FLOOR)]))[0]
	enemy.remove_from_group(Enemy.GROUP_ALL)    # üstüne değil, boşa uçsun
	var stone := (load("res://scenes/leap_stone.tscn") as PackedScene).instantiate() as LeapStone
	stone.position = Vector2(SPOT - 280.0, FLOOR)
	world._room.add_child(stone)
	made.append(stone)
	player.place_at(stone.position)
	await _frames(20)
	var far := enemy.awareness.state == EnemyAwareness.State.PATROL
	Input.action_press(&"move_right")
	await _frames(1)
	Input.action_press(&"dash")
	await _frames(2)
	Input.action_release(&"dash")
	var flew := player.state == Player.State.LEAP
	await _until(func() -> bool: return enemy.awareness.state != EnemyAwareness.State.PATROL or player.state != Player.State.LEAP, 60)
	Input.action_release(&"move_right")
	_check("%s: tastan ucani havadayken gorur" % kind, far and flew and player.state == Player.State.LEAP, Player.State.keys()[player.state])
	enemy.add_to_group(Enemy.GROUP_ALL)
	_judge("tastan ucarken", kind, STRIKES, await _watch(enemy))


## Yanından geçip arkasında kalan: unutmaz, döner, peşinden gelir ya da atar
func _check_run_past(kind: String) -> void:
	var enemy := await _set_scene(kind, Vector2(-120, 0), "")
	await _until(func() -> bool: return enemy.awareness.is_fighting(), 60)
	player.place_at(Vector2(SPOT + 150.0, FLOOR))
	var seen := await _watch(enemy)
	var turned := await _wait_until(func() -> bool: return float(enemy.get(&"facing")) == signf(player.global_position.x - enemy.global_position.x), 150)
	_check("%s: yanindan kosup gecen unutulmaz, ona doner" % kind, enemy.awareness.is_fighting() and turned < 2.5, turned)
	_judge("kosup gecince", kind, STRIKES, seen)


## Görüşten çıkınca: 2,5 sn arar, son gördüğü yere gider, iki yana bakar, devriyesine döner
func _check_lost(kind: String) -> void:
	var enemy := await _set_scene(kind, Vector2(-150, 0), "")
	var asked := [0]                         # hamleye kaç kez kalktı
	enemy.attack_gate = func(_enemy: Enemy, _lead: float) -> bool:
		asked[0] += 1
		return false
	enemy.awareness._settings = enemy.awareness._settings.duplicate() as AwarenessSettings
	await _until(func() -> bool: return enemy.awareness.is_fighting(), 60)
	await _frames(6)
	enemy.position.x = SPOT
	_block(Rect2(SPOT - 190.0, FLOOR - 120.0, 16.0, 120.0))
	player.place_at(Vector2(SPOT - 215.0, FLOOR))
	await _frames(1)
	asked[0] = 0
	var last := enemy.awareness.last_seen.x
	var spawn := enemy.awareness._patrol.center
	var searching := await _wait_until(func() -> bool: return enemy.awareness.state == EnemyAwareness.State.SEARCH, 240)
	_check("%s: gorusten cikani 2,5 sn sonra arar" % kind, absf(searching - 2.5) < 0.06, searching)
	if kind != BOAR:                         # domuz bildiği yere koşar, duvara çarpar
		_check("  gormedigine hamle yapmaz", asked[0] == 0, asked[0])
	var nearest := INF
	var sides: Dictionary[float, float] = {}
	var time := 0.0
	while enemy.awareness.state == EnemyAwareness.State.SEARCH and time < 12.0:
		await _frames(1)
		time += 1.0 / 60.0
		nearest = minf(nearest, absf(enemy.position.x - last))
		if enemy.awareness._looks > 0:
			sides[enemy.awareness.look] = sides.get(enemy.awareness.look, 0.0) + 1.0 / 60.0
	_check("  son gordugu yere gider, iki yana 0,5'er sn bakar", nearest < 10.0 and sides.size() == 2 and absf(sides.values().min() - 0.5) < 0.06, [nearest, sides])
	enemy.awareness._patrol._resting = 0.05
	var back := await _wait_until(func() -> bool: return absf(enemy.position.x - spawn) <= enemy.awareness._settings.patrol_reach + Pacing.FAR, 900)
	_check("  devriyesine doner", enemy.awareness.state == EnemyAwareness.State.PATROL and back < 15.0, back)
	table["gorusten cikinca"] = table.get("gorusten cikinca", []) + ["arar, doner"]


func _judge(title: String, kind: String, wanted: String, seen: Seen) -> void:
	var ok := seen.dropped < 1.0 if wanted != DROPS else absf(seen.dropped - KNEE_DEEP) < 1.0
	match wanted:
		DROPS:
			ok = ok and seen.landed >= 0.0 and seen.struck - seen.landed >= 0.3
		PATROLS:
			ok = ok and seen.noticed < 0.0 and seen.struck < 0.0
		STRIKES:
			ok = ok and seen.noticed >= 0.0 and seen.struck >= 0.0
		PACES:
			ok = ok and seen.fought >= 0.0 and seen.struck < 0.0 and seen.walked > 20.0 and seen.stood < 1.5 and seen.hits == 0
		HOLDS:
			ok = ok and seen.fought >= 0.0 and seen.struck < 0.0 and seen.faced and seen.hits == 0
	var found := "fark %s, hamle %s, yurudu %.0f, en uzun durus %.1f DBG %s %s" % ["yok" if seen.noticed < 0.0 else "%.2f" % seen.noticed, "yok" if seen.struck < 0.0 else "%.2f" % seen.struck, seen.walked, seen.stood, seen.dropped, seen.landed]
	if not table.has(title):
		table[title] = []
	table[title].append("%s%s" % [wanted, "" if ok else " (DEGIL)"])
	_check("%s, oyuncu %s: %s" % [kind, title, wanted], ok, found)


func _print_table() -> void:
	print("%-32s %-18s %-18s %-18s %-18s %-18s" % ["OYUNCU", KORMOS, ARCHER, BOAR, CHIEF, AXE_NEW])
	for title: String in table:
		print("%-32s %-18s %-18s %-18s %-18s %-18s" % ([title] + table[title]))


# ---------------- Fark etme, haber ----------------

## Körmös ve domuz: 0,3 sn durur, döner, 2 birim kalkıp oturur, ayağından kırıntı çıkar
func _check_notice() -> void:
	for kind: String in [KORMOS, BOAR, AXE_NEW]:
		var enemy := await _set_scene(kind, Vector2(50, 0), "")
		var picture := enemy.get_node(^"Visual") as Node2D
		var crumbs := world.smash.watch.crumbs
		await _until(func() -> bool: return enemy.awareness.state == EnemyAwareness.State.NOTICE, 20)
		var highest := 0.0
		var shown := 0
		var moved := 0.0
		var time := 0
		var turned := -1
		while enemy.awareness.state == EnemyAwareness.State.NOTICE and time < 60:
			time += 1
			turned = time if turned < 0 and float(enemy.get(&"facing")) == 1.0 else turned
			highest = minf(highest, picture.position.y)
			shown = maxi(shown, crumbs._grains.size())
			moved += absf(enemy.get_position_delta().x)
			await _frames(1)
		await _frames(12)
		_check("%s fark edince 0,3 sn durur" % kind, absf(time / 60.0 - 0.3) < 0.04 and moved < 1.0, "%.2f sn, %.1f birim" % [time / 60.0, moved])
		var hopped := highest <= -1.7 and highest >= -2.1 and is_zero_approx(picture.position.y)
		if kind == AXE_NEW:                                  # kendi fark etme kareleri var: ziplamaz (check_kormos_yeni)
			hopped = highest == 0.0
		_check("  hemen doner, %s, kirinti cikar" % ("ziplamaz" if kind == AXE_NEW else "2 birim kalkip oturur"), turned in [1, 2] and hopped and shown >= 9, [turned, highest, picture.position.y, shown])
		_check("  kirintisi turkuaz degil", crumbs._grains.all(func(grain: Crumbs.Grain) -> bool: return grain.color in world.smash.watch.soil))


## Okçu beklemez: gördükten sonra en geç 0,2 sn'de gerer; arkasında duyduğuna da
func _check_archer_eye() -> void:
	for off: float in [-160.0, -120.0, -60.0, 50.0]:
		var archer := await _set_scene(ARCHER, Vector2(off, 0), "")
		var seen := await _watch(archer, 1.0)
		_check("Okcu, oyuncu %+.0f'de: gorunce hemen gerer" % off, seen.noticed >= 0.0 and seen.struck - seen.noticed <= 0.2, "%.2f sn" % (seen.struck - seen.noticed))


## Gören, 120 birim içindeki ve arada engel olmayan arkadaşını 0,2-0,4 sn sonra uyandırır; haber bir kişiden öteye gitmez
func _check_call() -> void:
	for part: Array in [["90 birim otedeki", 90.0, false, true], ["130 otedeki", 130.0, false, false], ["duvarin ardindaki", 90.0, true, false]]:
		var delays: Array[float] = []
		for i in 6:
			var pair := await _stage([KORMOS, KORMOS], [Vector2(SPOT, FLOOR), Vector2(SPOT + part[1], FLOOR)])
			_turn(pair[1], 1.0)
			if part[2]:
				_block(Rect2(SPOT + 40.0, FLOOR - 80.0, 10.0, 80.0))
				await _frames(2)
			player.place_at(Vector2(SPOT - 120.0, FLOOR))
			await _until(func() -> bool: return pair[0].awareness.state == EnemyAwareness.State.NOTICE, 20)
			pair[0].set_physics_process(false)     # yürüyüp aralarını açmasın
			var wait := await _wait_until(func() -> bool: return pair[1].awareness.state != EnemyAwareness.State.PATROL, 60)
			delays.append(wait)
		var called := delays.all(func(wait: float) -> bool: return wait >= 0.15 and wait <= 0.43)
		_check("haber: %s arkadasi %s" % [part[0], "0,2-0,4 sn sonra uyanir" if part[3] else "uyanmaz"], called if part[3] else delays.min() >= 1.0, delays)
	var row := await _stage([KORMOS, KORMOS, KORMOS], [Vector2(SPOT, FLOOR), Vector2(SPOT + 100.0, FLOOR), Vector2(SPOT + 200.0, FLOOR)])
	for enemy: Enemy in row.slice(1):
		_turn(enemy, 1.0)
	player.place_at(Vector2(SPOT - 150.0, FLOOR))
	await _frames(12)
	for enemy: Enemy in row:
		enemy.set_physics_process(false)
	await _frames(80)
	_check("  haber zincirlenmez: arkadasin arkadasi uyanmaz", row[1].awareness.is_fighting() and row[2].awareness.state == EnemyAwareness.State.PATROL, row.map(func(enemy: Enemy) -> int: return enemy.awareness.state))


## Vurulan hemen savaşa geçer, irkilme beklemez
func _check_wake() -> void:
	for kind: String in SCENES:
		var enemy := await _set_scene(kind, Vector2(120, 0), "")
		await _frames(30)
		var asleep := enemy.awareness.state == EnemyAwareness.State.PATROL
		enemy.take_hit(HitData.create(1, -1.0, 0.0, player.global_position.x))
		await _frames(1)
		_check("%s arkadan vurulunca ayni anda savasta" % kind, asleep and enemy.awareness.is_fighting() and enemy.hp == enemy.max_hp - (5 if kind == CHIEF else 10), enemy.hp)   # Baş Körmös'te omuz demiri: yarı hasar


## Dalgayla gelen baştan savaştadır, hiç unutmaz
func _check_wave_knows() -> void:
	await _cross_line(SLAM)
	await _until(func() -> bool: return world.fight.coming() == 0 and _living().size() == 3, 200)
	var knew := _living().all(func(enemy: Enemy) -> bool: return enemy.awareness.is_fighting())
	player.place_at(Vector2(START, 208.0))
	var forgot := 0
	for i in 300:
		player.health.fill()
		await _frames(1)
		forgot += int(_living().any(func(enemy: Enemy) -> bool: return not enemy.awareness.is_fighting()))
	_check("cakilanlar inince savasta, 5 sn gormeseler de unutmaz", knew and forgot == 0, forgot)


## Perdenin iki yanı, 3. oda: ne devriyedeki ne savaştaki boşa balta sallar; perde kırılınca görür
func _check_curtain_room() -> void:
	for always: bool in [false, true]:
		await _open_room(2)
		var top := _of(Kormos).filter(func(enemy: Enemy) -> bool: return enemy.position.y < 200.0)[0] as Kormos
		top.awareness._patrol.center = 645.0
		top.position.x = 645.0
		if always:
			top.awareness.stay_alert()
		player.place_at(Vector2(590.0, 144.0))
		player.collision_layer = 2
		Input.action_press(&"move_right")        # perdeye dayanır
		await _frames(12)
		Input.action_release(&"move_right")
		var swings := 0
		var nearest := INF
		for i in 300:
			await _frames(1)
			swings += int(top.state > Kormos.State.WALK)
			nearest = minf(nearest, absf(top.position.x - player.global_position.x))
		_check("perdenin ardindaki Kormos (%s) balta sallamaz" % ("savasta" if always else "devriyede"), swings == 0 and nearest < (34.0 if always else 60.0) and (always or top.awareness.state == EnemyAwareness.State.PATROL), [swings, nearest])
		var wall := _all("StaticBody2D").filter(func(body: Node) -> bool: return body is CrackedWall)[0] as CrackedWall
		wall.collision_layer = 0
		top.position.x = 650.0
		_check("  perde kalkinca vurur", await _until(func() -> bool: return top.state == Kormos.State.RAISE, 240))


## Diziliş, oyuncuyu fark etmemiş olanı yerinden oynatmaz
func _check_ranks_ignore() -> void:
	var pair := await _stage([KORMOS, KORMOS], [Vector2(SPOT, FLOOR), Vector2(SPOT + 10.0, FLOOR)])
	player.place_at(Vector2(SPOT - 250.0, FLOOR))
	await _frames(60)
	_check("fark etmeyen ust uste iki Kormos dizilmez", pair.all(func(enemy: Enemy) -> bool: return (enemy as Kormos).order == Kormos.Order.NONE and enemy.awareness.state == EnemyAwareness.State.PATROL))


# ---------------- Devriye ----------------

## 60 sn, üç oda, oyuncu görünmez: kimse basamağından düşmez, yerinin çevresinde kalır, heykel gibi durmaz, ayağı kaymaz
func _check_patrol() -> void:
	for index in 3:
		await _open_room(index)
		player.collision_layer = 0
		var crowd := _living()
		var from := crowd.map(func(enemy: Enemy) -> Vector2: return enemy.position)
		var low := from.map(func(place: Vector2) -> float: return place.x)
		var high := low.duplicate()
		var fell := 0
		var slid := 0.0
		var closest := INF
		var still: Array[float] = []
		var most: Array[float] = []
		var turns: Array[Array] = []
		var faces: Array[float] = []
		for enemy: Enemy in crowd:
			still.append(0.0)
			most.append(0.0)
			turns.append([])
			faces.append(float(enemy.get(&"facing")))
		for tick in 3600:
			var left: Array[float] = []
			for enemy: Enemy in crowd:
				left.append(enemy.way_to_halt() if int(enemy.get(&"state")) == 1 else 0.0)
			await _frames(1)
			for i in crowd.size():
				var enemy := crowd[i]
				low[i] = minf(low[i], enemy.position.x)
				high[i] = maxf(high[i], enemy.position.x)
				fell += int(absf(enemy.position.y - from[i].y) > 0.5)
				if int(enemy.get(&"state")) == 0 and left[i] > 0.0:
					slid = maxf(slid, left[i])
				var turned := float(enemy.get(&"facing")) != faces[i]
				if turned:
					faces[i] = float(enemy.get(&"facing"))
					turns[i].append(tick)
				still[i] = 0.0 if turned or absf(enemy.get_position_delta().x) > 0.05 else still[i] + 1.0 / 60.0
				most[i] = maxf(most[i], still[i])
			closest = minf(closest, _closest(crowd))
		player.collision_layer = 2
		var spans := range(crowd.size()).map(func(i: int) -> float: return high[i] - low[i])
		_check("%d. oda, 60 sn devriye: kenardan dusen yok" % (index + 1), fell == 0, fell)
		_check("  hepsi gezer, yerinden 56 birimden cok uzaklasmaz", range(crowd.size()).all(func(i: int) -> bool: return spans[i] > (15.0 if crowd[i] is KormosArcher else 45.0) and high[i] - from[i].x < 57.0 and from[i].x - low[i] < 57.0), spans)
		_check("  donmeden en cok 2,6 sn durur", most.max() <= 2.6, most)
		_check("  durunca ayak kaymaz: adim, durus karesinde biter", slid < 1.0, slid)
		_check("  ust uste yurumezler", closest >= APART, closest)
		if crowd.size() > 1:
			var together := (turns[0] as Array).filter(func(tick: int) -> bool: return (turns[1] as Array).any(func(other: int) -> bool: return absi(other - tick) <= 6)).size()
			_check("  ilk ikisi es adim gezmez", together <= turns[0].size() / 3, "%d / %d donus birlikte" % [together, turns[0].size()])


## Domuz oyunda yalnız dalgayla gelir; yerinde duran domuz da devriye atar
func _check_boar_patrol() -> void:
	var boar := (await _stage([BOAR], [Vector2(SPOT, FLOOR)]))[0]
	_block(Rect2(SPOT - 60.0, FLOOR - 64.0, 130.0, 64.0))
	boar.position.y = FLOOR - 64.0
	boar.awareness._patrol._resting = 0.5
	player.collision_layer = 0
	await _frames(4)
	boar.position = Vector2(SPOT, FLOOR - 64.0)
	var low := SPOT
	var high := SPOT
	var fell := 0
	var fastest := 0.0
	for tick in 3600:
		await _frames(1)
		low = minf(low, boar.position.x)
		high = maxf(high, boar.position.x)
		fell += int(boar.position.y > FLOOR - 63.0)
		fastest = maxf(fastest, absf(boar.velocity.x))
	player.collision_layer = 2
	_check("domuz basamaginda 60 sn: dusmez, 20 birim/sn yurur, eselemez", fell == 0 and high - low > 30.0 and absf(fastest - 20.0) < 0.1, [high - low, fastest])


## Yetişemedikleri oyuncunun altında gezinen iki Körmös de üst üste yürümez
func _check_pair_below() -> void:
	var pair := await _stage([KORMOS, KORMOS], [Vector2(SPOT, FLOOR), Vector2(SPOT + 60.0, FLOOR)])
	_block(Rect2(SPOT - 200.0, FLOOR - 64.0, 140.0, 64.0))
	await _frames(2)
	player.place_at(Vector2(SPOT - 68.0, FLOOR - 64.0))
	await _until(func() -> bool: return pair.all(func(enemy: Enemy) -> bool: return enemy.awareness.is_out_of_reach()), 200)
	var closest := INF
	var both := 0
	var still := [0.0, 0.0]
	var most := [0.0, 0.0]
	var faces := pair.map(func(enemy: Enemy) -> float: return enemy.awareness.look)
	for tick in 1200:
		await _frames(1)
		closest = minf(closest, _closest(pair))
		both += int(pair.all(func(enemy: Enemy) -> bool: return enemy.awareness.is_out_of_reach()))
		for i in 2:
			var turned: bool = pair[i].awareness.look != faces[i]
			faces[i] = pair[i].awareness.look
			still[i] = 0.0 if turned or absf(pair[i].get_position_delta().x) > 0.05 else still[i] + 1.0 / 60.0
			most[i] = maxf(most[i], still[i])
	_check("altta gezinen iki Kormos ust uste yurumez", closest >= APART and both > 600, "en yakin %.0f, %d karede ikisi de gezindi" % [closest, both])
	_check("  ikisi de heykel gibi durmaz: donmeden en cok 1,2 sn", most.max() < 1.2, most)


## Oyuncu yukarıda ötekine yürürse altındaki de peşinden gelir
func _check_follow_below() -> void:
	var kormos := (await _stage([KORMOS], [Vector2(SPOT, FLOOR)]))[0]
	_block(Rect2(SPOT - 120.0, FLOOR - 70.0, 24.0, 8.0), true)
	_block(Rect2(SPOT + 160.0, FLOOR - 70.0, 24.0, 8.0), true)
	await _frames(2)
	var gaps: Array[float] = []
	for x: float in [SPOT - 108.0, SPOT + 172.0]:
		player.place_at(Vector2(x, FLOOR - 70.0))
		var gap := INF
		for tick in 480:
			await _frames(1)
			gap = minf(gap, absf(kormos.position.x - x))
		gaps.append(gap)
	_check("yukaridaki oyuncu yer degistirince altindaki pesinden gelir", gaps.max() < 50.0, gaps)


## Gezinme kuralı tek başına: dar yerde de yürür; iki düşmanın zarı ayrıdır
func _check_pacing_rule() -> void:
	var x := [46.0]
	var pacing := Pacing.new(50.0, Vector2(0.4, 0.8), func(side: float, _far: float) -> bool: return side > 0.0 or x[0] > 45.0)
	pacing.begin(0.0, -1.0)
	var walked := 0.0
	for tick in 1200:
		var step := pacing.step(1.0 / 60.0, x[0]) * 0.75
		x[0] += step
		walked += absf(step)
	_check("alaninin ucunda duvara sikisan da gezinir (20 sn'de yol)", walked > 300.0, walked)
	var other := Pacing.new(50.0, Vector2(0.4, 0.8), func(_side: float, _far: float) -> bool: return true)
	_check("  iki dusmanin zari ayri", pacing._dice.seed != other._dice.seed)


## Aynı zemindeki en yakın ikilinin arası
func _closest(crowd: Array[Enemy]) -> float:
	var least := INF
	for i in crowd.size():
		for other: Enemy in crowd.slice(i + 1):
			if absf(other.position.y - crowd[i].position.y) < 20.0:
				least = minf(least, absf(other.position.x - crowd[i].position.x))
	return least


# ---------------- Kaç vuruşta ----------------

## Gerçek tuşlarla: kombo ve ağır vuruş. Tablo, Şef'in tarifindeki
func _check_blows() -> void:
	var wanted := {
		"Yeni geldin": [[4, 2], [2, 1], [6, 3], [30, 7], [4, 2]],
		"Ustalığı aldın": [[3, 1], [2, 1], [5, 2], [22, 5], [3, 1]],
		"Güçlenmeden 2. bölge": [[5, 2], [3, 1], [9, 4], [30, 7], [5, 2]],
		"Güçlenip geri döndün": [[2, 1], [1, 1], [3, 1], [12, 3], [2, 1]],
	}
	for index in world.powers.size():
		world.power_index = index
		var line := []
		for kind: String in SCENES:
			line.append([await _count_blows(kind, false), await _count_blows(kind, true)])
		_check("%s: kac vurusta (kombo, agir) Kormos, Okcu, domuz, Bas Kormos, yeni baltali" % world.power_title(), line == wanted[world.power_title()], line)
	world.power_index = 0


## Karşısında duran düşmanı öldürene dek vurur. heavy: yalnız ağır vuruş değer.
## Baş Körmös'te yalnız kombo, demirleri hiç koparmadan demektir (yarı hasar): 30 vuruş; demirleri koparan çok daha az vurur (check_chief)
func _count_blows(kind: String, heavy: bool) -> int:
	var enemy := (await _stage([kind], [Vector2(SPOT, FLOOR)]))[0]
	enemy.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
	enemy.awareness._settings = enemy.awareness._settings.duplicate() as AwarenessSettings
	player.place_at(Vector2(SPOT - 60.0, FLOOR))
	player.facing = 1.0
	await _frames(20)
	var blows := [0]
	enemy.hurtbox.hit_received.connect(func(_hit: HitData) -> void: blows[0] += 1)
	for tick in 900:
		if not is_instance_valid(enemy) or enemy.dead:
			break
		var away := heavy and player.combat.move != PlayerCombat.Move.HEAVY
		enemy.position.x = player.global_position.x + (220.0 if away else 30.0)
		enemy.velocity = Vector2.ZERO
		if heavy:
			if not player.combat.is_attacking() and not player.combat.is_charging():
				Input.action_release(&"attack")
				await _frames(2)
			Input.action_press(&"attack")
		elif tick % 8 == 0:
			Input.action_press(&"attack")
		elif tick % 8 == 3:
			Input.action_release(&"attack")
		await _frames(1)
	Input.action_release(&"attack")
	return blows[0]


## Taştan gelen çakış 3, sıradan çakış 2 sayılır
func _check_slams() -> void:
	var kormos := (await _stage([KORMOS], [Vector2(SPOT, FLOOR)]))[0]
	kormos.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
	player.place_at(Vector2(SPOT - 10.0, FLOOR - 90.0))
	player.facing = 1.0
	await _frames(1)
	Input.action_press(&"move_down")
	await _frames(1)
	Input.action_press(&"attack")
	await _until(func() -> bool: return kormos.hp < kormos.max_hp, 60)
	_release_keys()
	_check("siradan cakis 2 sayilir", kormos.max_hp - kormos.hp == 20 and player.combat.move == PlayerCombat.Move.SLAM, kormos.max_hp - kormos.hp)
	kormos = (await _stage([KORMOS], [Vector2(SPOT, FLOOR)]))[0]
	kormos.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
	var stone := (load("res://scenes/leap_stone.tscn") as PackedScene).instantiate() as LeapStone
	stone.position = Vector2(SPOT - 150.0, FLOOR)
	world._room.add_child(stone)
	made.append(stone)
	player.place_at(stone.position)
	player.facing = 1.0
	await _frames(20)
	await _tap(&"dash")
	await _until(func() -> bool: return kormos.hp < kormos.max_hp, 90)
	_check("  tastan gelen 3", kormos.max_hp - kormos.hp == 30, kormos.max_hp - kormos.hp)


# ---------------- Ana oyun ----------------

func _check_main_untouched() -> void:
	var clean := true
	for path: String in ["res://data/enemies/kormos.tres", "res://data/enemies/boar.tres", "res://data/enemies/okcu_yeni.tres"]:
		clean = clean and (load(path) as EnemyStats).awareness == null
	_check("ana oyunun dusman verilerinde farkindalik yok", clean)
	var plain := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	world._room.add_child(plain)
	_check("  oradaki Kormos: farkindalik dugumu yok, hasar bire bir", plain.awareness == null and plain.damage_scale == 1.0 and plain.is_alert() and plain.sees_target() and plain.max_hp == 6)
	plain.queue_free()
