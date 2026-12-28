extends "res://tools/check_feel.gd"
## Yeni baltalı Körmös (yalnız deneme odası): sayfalar ve süreler, balta kutusu, savunma, efekt katmanları, sesler, ölüm klibi
## (düz, havada, duvar dibi, ince basamak, boşluk kenarı), göz ışığı ve fark etme anı, V tuşu, ağır çekim ve oda sırası. Eski Körmös ve kuralı değişmemiş olmalı. Pencere açmaz.
## godot --headless --fixed-fps 60 --path . res://tools/check_kormos_yeni.tscn   (APPDATA yolunda kut_demo olmalı)

const NEW := preload("res://scenes/kormos_yeni.tscn")
const OLD := preload("res://scenes/kormos.tscn")
const TRIAL := "res://scenes/trial/kormos_yeni_trial.tscn"
const HP := 500                              ## Denemeler yarıda ölmesin; hasar oyuncunun gücüyle çarpılır (ONE)

var bounces: Array[HitData] = []
var voice_log: Array[StringName] = []             ## Yeni baltalının çalınan sesleri, sırayla
var at_start: Array[StringName] = []          ## _new beklerken çalanlar


func _run() -> void:
	seed(1)
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	_old_untouched()
	_sheets()
	await _flat_room()
	await _walks_and_runs()
	await _swings()
	await _takes_hits()
	await _defends()
	await _only_one_defends()
	await _parried()
	await _switch_key()
	await _hears()
	await _others_stay_quiet()
	await _dies()
	await _dies_near_edges()
	await _notices()
	await _eyes()
	await _old_sounds_same()
	await _trial_room()
	_finish()


# ---------------- Veri ----------------

func _old_untouched() -> void:
	var old := load("res://data/enemies/kormos.tres") as KormosStats
	var rules := load("res://data/enemies/kormos_guard.tres") as GuardRules
	_check("eski Kormos: balta 40x45, savunma kurali kapali", old.axe_reach == Vector2(40, 45) and not rules.is_on and is_equal_approx(rules.hp_share, 1.43))
	var plain := OLD.instantiate() as Kormos
	_check("  eski sahne: kendi gorunusu, yeni siniftan degil", plain.get_script() == load("res://scripts/enemies/kormos.gd") and plain.get_node(^"Visual").get_script() == load("res://scripts/enemies/kormos_visual.gd"))
	plain.free()
	var new := load("res://data/enemies/kormos_yeni.tres") as KormosStats
	var differs: Array[String] = []
	for property: Dictionary in new.get_property_list():
		if property.usage & PROPERTY_USAGE_STORAGE and property.name not in ["script", "axe_reach"] and new.get(property.name) != old.get(property.name):
			differs.append(property.name)
	_check("yeni veri: can, hasar, sureler eskisiyle ayni", differs.is_empty(), differs)
	var tough := load("res://data/enemies/kormos_yeni_tough.tres") as ToughRules
	var was := load("res://data/enemies/kormos_tough.tres") as ToughRules
	_check("  sert kurali ayni sayilar", tough.is_on and tough.answer_time == was.answer_time and tough.stuck_time == was.stuck_time and tough.pull_time == was.pull_time and tough.glint.blades.size() == 15)
	var mine := load("res://data/enemies/kormos_yeni_guard.tres") as GuardRules
	_check("  yeni savunma acik, can carpani 1, parca yok", mine.is_on and mine.hp_share == 1.0 and not mine.piece_on and mine.pose == null and is_equal_approx(mine.answer_time, 0.5))


func _sheets() -> void:
	var kormos := NEW.instantiate() as Kormos
	var visual := kormos.get_node(^"Visual") as KormosVisualYeni
	var off: Array[String] = []
	var lowest: Array[String] = []
	var drop := []
	for sprite: Sprite2D in visual.find_children("*", "Sprite2D", true, false):
		if sprite.texture == null or sprite.name == "Eye":
			continue                                   # boş EyeGlow ve göz atlası
		var cell := Vector2i(sprite.texture.get_width() / sprite.hframes, sprite.texture.get_height() / sprite.vframes)
		if cell != Vector2i(606, 459) or sprite.offset != Vector2(-294, -457):
			off.append("%s %s" % [sprite.get_parent().name, cell])
	_check("her sayfanin hucresi ve ofseti ayni (hareketler arasinda ziplama yok)", off.is_empty(), off)
	# Ayak hizasi: duran karelerde en alt dolu satir zeminde (ofsetin 0'i); kosunun havadaki kareleri haric
	for name: String in ["stance", "walk", "attack", "guard", "reel", "hurt", "notice"]:
		var sheet := {"stance": [1, 1, 1], "walk": [8, 5, 40], "attack": [8, 5, 40], "guard": [6, 4, 22], "reel": [7, 4, 27], "hurt": [6, 3, 18], "notice": [9, 1, 9]}[name] as Array
		var image := (load("res://assets/character/kormos_yeni/%s.png" % name) as Texture2D).get_image()
		var worst := 0
		for i: int in sheet[2]:
			var used := image.get_region(Rect2i((i % sheet[0]) * 606, (i / sheet[0]) * 459, 606, 459)).get_used_rect()
			worst = maxi(worst, absi(used.end.y - 457))
		if worst > 8:
			drop.append("%s %d" % [name, worst])
	_check("ayaklar her karede zeminde (en cok 1 birim)", drop.is_empty(), drop)
	var attack := load("res://data/enemies/kormos_yeni_attack.tres") as TimedClip
	var data := load("res://data/enemies/kormos_yeni.tres") as KormosStats
	_check("vurus klibi: inis karesi (dizin 19) kaldirma + tutma biter bitmez", is_equal_approx(attack.start_of(19), data.axe_raise_time + data.axe_hold_time), attack.start_of(19))
	_check("  toplam sure hamleyle ayni", absf(attack.length() - (data.axe_raise_time + data.axe_hold_time + data.axe_active_time + data.axe_stuck_time + data.axe_pull_time)) < 0.001, attack.length())
	var bodies := (load("res://assets/character/kormos_yeni/attack.png") as Texture2D).get_image()
	var reach := 0.0
	for i in [19, 20, 21]:
		var used := bodies.get_region(Rect2i((i % 8) * 606, (i / 8) * 459, 606, 459)).get_used_rect()
		reach = maxf(reach, (-294 + used.position.x) * -0.125)       # sola bakar: en soldaki dolu piksel
	_check("balta kutusu resme esit: resimde %.1f, kutuda %.0f birim" % [reach, data.axe_reach.x], absf(reach - data.axe_reach.x) <= 2.0, reach)
	# Basan ayak yerde kaymaz (sayfa sola bakar: geri giden topuk sağa gider)
	for part: Array in [["walk", 8, 5, visual.walk_clip], ["run", 6, 4, visual.run_clip]]:
		var clip := part[3] as WalkCycle
		var path := "res://assets/character/kormos_yeni/%s.png" % part[0]
		var step := clip.distance / clip.frame_count / 0.125
		var slide := _planted_slide(path, part[1], part[2], clip.frame_count, -step)
		var apart := _planted_slide(path, part[1], part[2], clip.frame_count, -step * 1.6)
		_check("%s: basan ayak kaymaz (kare basina ortanca %.1f piksel = %.2f birim)" % [part[0], slide, slide * 0.125], slide <= 6.0 and apart > slide, [slide, apart])
	kormos.free()


## Basan ayağın kare başına artık kayması (sayfa pikseli, ortanca). Her karede alt 6 sıradaki öbeklerin topuk ucu alınır;
## iki karede de ayak yerdeyse, topuk `step` kadar geriye kaydırılınca sonraki karedeki en yakın topuktan ne kadar ayrı
func _planted_slide(path: String, columns: int, rows: int, count: int, step: float) -> float:
	var image := (load(path) as Texture2D).get_image()
	image.decompress()
	var cell := Vector2i(image.get_width() / columns, image.get_height() / rows)
	var lows: Array[int] = []
	var heels: Array = []
	for frame in count:
		var origin := Vector2i(frame % columns, frame / columns) * cell
		var low := -1
		for y in range(cell.y - 1, -1, -1):
			for x in cell.x:
				if image.get_pixel(origin.x + x, origin.y + y).a > 0.0:
					low = y
					break
			if low >= 0:
				break
		var found: Array[int] = []
		var last := -10
		for x in cell.x:
			var solid := false
			for y in range(low - 5, low + 1):
				solid = solid or image.get_pixel(origin.x + x, origin.y + y).a > 0.0
			if solid:
				if x - last > 3:
					found.append(x)
				last = x
		lows.append(low)
		heels.append(found)
	var ground: int = lows.max()
	var misses: Array[float] = []
	for frame in count:
		var next := (frame + 1) % count
		if ground - lows[frame] > 3 or ground - lows[next] > 3:
			continue
		var best := INF
		for heel: int in heels[frame]:
			for other: int in heels[next]:
				best = minf(best, absf(heel - step - other))
		misses.append(best)
	if misses.size() < count / 4:
		return INF
	misses.sort()
	return misses[misses.size() / 2]


# ---------------- Yardımcılar ----------------

## Düz odada, oyuncunun gap kadar sağında yeni baltalı; kendiliğinden balta kaldırmaz
func _new(gap: float, guards: bool = false) -> KormosYeni:
	_let_go()
	await _until(func() -> bool: return Engine.time_scale == 1.0, 40)
	await _flat_room()
	for enemy: Enemy in _living():
		enemy.free()
	for node: Node in world.fight.get_children():
		if node is HitSpark:
			node.free()
	player.health.fill()
	player._iframe_timer = 0.0
	player.combat.drop_order()
	player.place_at(Vector2(400.0, FLOOR))
	player.facing = 1.0
	var kormos := _add(400.0 + gap, guards)
	kormos._cooldown = 9.0
	kormos.hp = HP
	kormos.max_hp = HP
	bounces.clear()
	await _frames(3)
	at_start = voice_log.duplicate()
	voice_log.clear()
	return kormos


func _add(x: float, guards: bool) -> KormosYeni:
	var kormos := NEW.instantiate() as KormosYeni
	kormos.stats = world.fight._tempo.tuned(kormos.stats)
	world.fight._power.prepare(kormos)
	kormos.attack_gate = world.fight._may_attack
	if not guards:
		kormos.guard_rules = null
	kormos.position = Vector2(x, FLOOR)
	world.fight._admit(kormos)
	var voice := kormos.get_node(^"Sounds") as KormosYeniSounds
	for kind: StringName in voice.sounds:
		voice.sounds[kind].played.connect(func(_variant: int, _pitch: float, _level: float) -> void: voice_log.append(kind))
	if kormos.guard:
		kormos.guard.bounced.connect(func(hit: HitData) -> void: bounces.append(hit))
	return kormos


func _picture(kormos: KormosYeni) -> KormosVisualYeni:
	return kormos.visual as KormosVisualYeni


func _shown(kormos: KormosYeni) -> String:
	var visible := kormos.visual.figure.get_children().filter(func(one: Node) -> bool: return one is Node2D and not one is AxeGlint and one.name != "Eye" and (one as Node2D).visible)
	return "" if visible.is_empty() else String(visible[0].name)


func _sparks() -> Array[Node]:
	return world.fight.get_children().filter(func(node: Node) -> bool: return node is HitSpark)


func _spark_names() -> Array:
	return _sparks().map(func(node: Node) -> String: return (node as HitSpark).texture.resource_path.get_file().get_basename())


func _strike(kormos: KormosYeni, knockback: float = COMBO_PUSH, crushing: bool = false, direction: float = 1.0) -> HitData:
	var hit := HitData.create(3 if crushing else 1, direction, knockback, player.global_position.x)
	hit.crushing = crushing
	kormos.take_hit(hit)
	return hit


## Bir canlık vuruşun götürdüğü
func _one(kormos: Kormos) -> int:
	return roundi(kormos.damage_scale)


# ---------------- Yürüyüş ve koşu ----------------

func _walks_and_runs() -> void:
	var kormos := await _new(140.0)
	await _until(func() -> bool: return kormos.velocity.x == -85.0, 90)
	await _frames(4)
	_check("kovalarken 85 ile kosu sayfasi", _picture(kormos).is_running and _shown(kormos) == "Walk" and (kormos.visual.walk_figure.get_node(^"Body") as Sprite2D).texture.resource_path.ends_with("run.png"), [kormos.velocity.x, _shown(kormos)])
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE or absf(kormos.global_position.x - player.global_position.x) < 40.0, 120)
	kormos = await _new(200.0)
	kormos._data = kormos._data.duplicate()
	kormos._data.walk_speed = 28.0
	await _frames(30)
	_check("yavas yuruyus (28) yuruyus sayfasi", not _picture(kormos).is_running and (kormos.visual.walk_figure.get_node(^"Body") as Sprite2D).texture.resource_path.ends_with("walk.png"), _shown(kormos))


# ---------------- Balta ----------------

func _swings() -> void:
	var kormos := await _new(30.0)
	var hp := player.health.hp
	kormos._cooldown = 0.0
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE, 30)
	_check("vurus: kaldirirken goz yanar", kormos.visual.eyes_lit() and _shown(kormos) == "Attack")
	await _until(func() -> bool: return kormos.state == Kormos.State.STRIKE, 60)
	await _frames(1)
	var frame := (kormos.visual.attack_figure.get_node(^"Body") as Sprite2D).frame
	_check("  isabet aninda balta inmis (kare 19-20), goz sonuk", frame >= 19 and frame <= 20 and not kormos.visual.eyes_lit(), frame)
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK, 20)
	_check("  cirak bir can yer", player.health.hp == hp - 1, player.health.hp)
	kormos = await _new(46.0)
	hp = player.health.hp
	kormos.attack_gate = Callable()
	kormos._data = kormos._data.duplicate()
	kormos._data.walk_speed = 0.0
	kormos.position = Vector2(446.0, FLOOR)
	kormos.velocity = Vector2.ZERO
	kormos._enter(Kormos.State.RAISE)
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK, 70)
	_check("  46 birim (baltanin ulasmadigi yer) disinda can gitmez", player.health.hp == hp, player.health.hp)


# ---------------- Vuruş yeme ----------------

func _takes_hits() -> void:
	var kormos := await _new(34.0)
	_strike(kormos)
	_check("hafif vurus: irkilir, kucuk kivilcim", kormos.hp == HP - _one(kormos) and _shown(kormos) == "Hurt" and (kormos.visual.hurt_figure.get_node(^"Body") as Sprite2D).frame == 0 and _spark_names() == ["fx_light_a"], [kormos.hp, _spark_names()])
	await _frames(12)
	_check("  0,12 sn'de duraga doner", _shown(kormos) != "Hurt", _shown(kormos))
	_strike(kormos)
	_check("  ikinci hafif vurus oteki yone yatik kivilcim", "fx_light_b" in _spark_names(), _spark_names())
	kormos = await _new(34.0)
	_strike(kormos, 200.0)
	_check("agir vurus: 0,30 sn sersem, buyuk kivilcim", kormos.state == Kormos.State.STAGGER and absf(kormos._timer - 0.3) < 0.001 and _spark_names() == ["fx_heavy"] and _shown(kormos) == "Hurt", [kormos._timer, _spark_names()])
	var frames: Array[int] = []
	for i in 20:
		await _frames(1)
		var at := (kormos.visual.hurt_figure.get_node(^"Body") as Sprite2D).frame
		if _shown(kormos) == "Hurt" and at not in frames:
			frames.append(at)
	_check("  savrulma kareleri sirayla oynar, 0,3 sn'de biter", frames.size() >= 10 and frames == frames.duplicate().reduce(func(sorted: Array, one: int) -> Array: sorted.append(one); sorted.sort(); return sorted, []) and kormos.state != Kormos.State.STAGGER, frames.size())
	await _frames(20)
	var alive := _sparks().size()
	_check("  kivilcimlar biter, ortada kalmaz", alive == 0, alive)


# ---------------- Savunma ----------------

func _defends() -> void:
	var kormos := await _new(34.0, true)
	await _until(kormos.guard.is_guarding, 40)
	_check("savunma: durusa gecer, kendi pozu gorunur", _shown(kormos) == "Guard" and kormos.guard is KormosGuardYeni, _shown(kormos))
	var hit := _strike(kormos)
	_check("  onden siradan vurus seker: can gitmez, sekme kivilcimi", kormos.hp == HP and hit.turned != null and _spark_names() == ["fx_bounce"], [kormos.hp, _spark_names()])
	_check("  karsilik baltasi kalkar, 0,5 sn'de iner", kormos.state == Kormos.State.RAISE and absf(kormos.hit_in() - 0.5) < 0.03, kormos.hit_in())
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	await _frames(2)
	_check("  once itme resmi, goz yanar (uyari)", _shown(kormos) == "Guard" and kormos.visual.eyes_lit(), _shown(kormos))
	await _frames(14)
	_check("  itme biter, balta kalkisi gorunur", _shown(kormos) == "Attack" and kormos.visual.eyes_lit(), _shown(kormos))
	await _until(func() -> bool: return kormos.hit_in() <= 0.12, 40)
	Input.action_press(&"parry")
	await _until(func() -> bool: return kormos.state == Kormos.State.STAGGER, 30)
	_let_go()
	_check("  karsilik parry'lenince sendeler, parry patlamasi", kormos.state == Kormos.State.STAGGER and player.health.is_full() and "fx_parry" in _spark_names() and absf(kormos._timer - 0.8) < 0.05, [kormos._timer, _spark_names()])
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)

	kormos = await _new(34.0, true)
	await _until(kormos.guard.is_guarding, 40)
	_strike(kormos, 120.0, true)
	_check("agir vurus savunmayi kirar: savrulma ve sendeleme, 0,8 sn", kormos.hp == HP - 3 * _one(kormos) and kormos.state == Kormos.State.STAGGER and _shown(kormos) == "Reel" and absf(kormos._timer - 0.8) < 0.001, [kormos.hp, _shown(kormos), kormos._timer])
	await _frames(20)
	var frame := (kormos.visual.reel_figure.get_node(^"Body") as Sprite2D).frame
	_check("  sendeleme dongusunde", frame >= 10 and frame <= 16, frame)
	_strike(kormos)
	_check("  sendelerken hafif vurus: tepki bastan baslamaz", _shown(kormos) == "Reel" and absf(kormos.visual.figure.position.x) > 0.5, [_shown(kormos), kormos.visual.figure.position.x])
	_strike(kormos, 200.0)
	_check("  sendelerken agir vurus: agir savrulma gorunur", _shown(kormos) == "Hurt" and "fx_heavy" in _spark_names(), _shown(kormos))
	await _frames(20)
	_check("    sonra sendeleme surer", _shown(kormos) == "Reel", _shown(kormos))
	await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER, 90)
	kormos._cooldown = 9.0
	await _frames(60)
	_check("  kirilan savunma bir daha kurulmaz (KormosGuard kurali)", not kormos.guard.in_stance() and not kormos.guard.has_iron())

	kormos = await _new(34.0, true)
	await _until(kormos.guard.is_guarding, 40)
	hit = _strike(kormos, COMBO_PUSH, false, -1.0)
	_check("arkadan vurus isler", kormos.hp == HP - _one(kormos) and hit.turned == null, kormos.hp)


func _only_one_defends() -> void:
	var first := await _new(50.0, true)
	var second := _add(470.0, true)
	second._cooldown = 9.0
	var most := 0
	var seen := false
	for i in 180:
		await _frames(1)
		var up := int(first.guard.in_stance()) + int(second.guard.in_stance())
		most = maxi(most, up)
		seen = seen or up == 1
	_check("iki baltalidan ayni anda en cok biri savunur", seen and most == 1, most)


func _parried() -> void:
	var kormos := await _new(30.0)
	kormos._cooldown = 0.0
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD, 60)
	await _until(func() -> bool: return kormos.hit_in() <= 0.1, 30)
	Input.action_press(&"parry")
	await _until(func() -> bool: return kormos.state == Kormos.State.STAGGER, 30)
	_let_go()
	_check("baltayi parry: silahlar deger, parry patlamasi", _shown(kormos) == "Attack" and _spark_names() == ["fx_parry"] and (kormos.visual.attack_figure.get_node(^"Body") as Sprite2D).frame == 19, [_shown(kormos), _spark_names()])
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
	await _frames(3)
	_check("  sonra savrulma", _shown(kormos) == "Reel" and (kormos.visual.reel_figure.get_node(^"Body") as Sprite2D).frame < 10, _shown(kormos))


# ---------------- Deneme tuşu ----------------

func _switch_key() -> void:
	var kormos := await _new(34.0)
	var label := KormosYeniSwitch.new()
	add_child(label)
	_check("tus yazisi .30", "0.30" in label.text, label.text)
	Input.parse_input_event(_key_press(KEY_V))
	Input.flush_buffered_events()
	await _frames(1)
	_check("  V: .60, yazar, yasayana islenir", "0.60" in label.text and is_equal_approx(kormos._data.stagger_time, 0.6), [label.text, kormos._data.stagger_time])
	_strike(kormos, 200.0)
	_check("  agir vurus .60 sersemletir", absf(kormos._timer - 0.6) < 0.001, kormos._timer)
	var fresh := _add(440.0, false)
	_check("  yeni gelen de .60", is_equal_approx(fresh._data.stagger_time, 0.6))
	_check("  veri dosyasi degismez", is_equal_approx((load("res://data/enemies/kormos_yeni.tres") as KormosStats).stagger_time, 0.3))
	Input.parse_input_event(_key_press(KEY_V))
	Input.flush_buffered_events()
	await _frames(1)
	_check("  V yine: .30", "0.30" in label.text and is_equal_approx(fresh._data.stagger_time, 0.3), label.text)
	label.free()


# ---------------- Sesler ----------------

func _sounded(kind: StringName) -> int:
	return voice_log.count(kind)


func _hears() -> void:
	var missing: Array = []
	var probe := await _new(150.0, true)
	var voice := probe.get_node(^"Sounds") as KormosYeniSounds
	for kind: StringName in voice.sounds:
		if voice.sounds[kind].variants.is_empty():
			missing.append(kind)
	_check("sesler: 19 ses, hepsinin dosyasi var; eski GuardSounds yok", voice.sounds.size() == 19 and missing.is_empty() and probe.get_children().all(func(node: Node) -> bool: return not node is GuardSounds), [voice.sounds.size(), missing])
	_check("  yuruyus ve kosu 6 cesit, sendeleme 2", voice.sounds[&"adim_yuru"].variants.size() == 6 and voice.sounds[&"adim_kosu"].variants.size() == 6 and voice.sounds[&"sendele"].variants.size() == 2)

	# Adım: ayak yere değen karede, yürürken yürüyüş, koşarken koşu
	var kormos := await _new(220.0)
	await _until(func() -> bool: return kormos.velocity.x == -85.0, 90)
	voice_log.clear()
	var from := kormos.global_position.x
	await _frames(60)
	var ran := from - kormos.global_position.x
	var clip := _picture(kormos).run_clip
	_check("  kosarken adim: %.0f birimde %d kez (adim basina %.1f)" % [ran, _sounded(&"adim_kosu"), clip.distance / 2.0], absf(_sounded(&"adim_kosu") - ran / (clip.distance / 2.0)) <= 1.0 and _sounded(&"adim_yuru") == 0, [_sounded(&"adim_kosu"), _sounded(&"adim_yuru")])
	kormos = await _new(220.0)
	kormos._data = kormos._data.duplicate()
	kormos._data.walk_speed = 28.0
	await _frames(20)
	voice_log.clear()
	from = kormos.global_position.x
	await _frames(180)
	ran = from - kormos.global_position.x
	clip = _picture(kormos).walk_clip
	_check("  yururken adim: %.0f birimde %d kez (adim basina %.1f)" % [ran, _sounded(&"adim_yuru"), clip.distance / 2.0], absf(_sounded(&"adim_yuru") - ran / (clip.distance / 2.0)) <= 1.0 and _sounded(&"adim_kosu") == 0, [_sounded(&"adim_yuru"), _sounded(&"adim_kosu")])
	kormos._data.walk_speed = 0.0
	await _frames(5)
	voice_log.clear()
	await _frames(60)
	_check("  dururken adim yok", voice_log.is_empty(), voice_log)

	# Balta: kaldırma, savurma, yere, sökme
	kormos = await _new(30.0)
	player.place_at(Vector2(200.0, FLOOR))
	kormos._data = kormos._data.duplicate()
	kormos._data.walk_speed = 0.0
	kormos._enter(Kormos.State.RAISE)
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK, 70)
	await _frames(3)
	_check("  balta: kaldir, savur, yere birer kez", _sounded(&"balta_kaldir") == 1 and _sounded(&"balta_savur") == 1 and _sounded(&"balta_yere") == 1 and voice_log.find(&"balta_savur") < voice_log.find(&"balta_yere"), voice_log)
	await _until(func() -> bool: return kormos.state == Kormos.State.IDLE or kormos.state == Kormos.State.WALK, 150)
	_check("  saplanip sokulunce sok", _sounded(&"balta_sok") == 1, voice_log)

	# Vuruş yeme
	kormos = await _new(34.0)
	_strike(kormos)
	await _frames(20)
	var hits := func() -> Array: return voice_log.filter(func(kind: StringName) -> bool: return kind in [&"isabet_hafif", &"isabet_agir", &"kirinti"])
	_check("  hafif vurus: yalniz hafif isabet", hits.call() == [&"isabet_hafif"], voice_log)
	voice_log.clear()
	_strike(kormos, 200.0)
	await _frames(60)
	_check("  agir vurus: agir isabet, sonra kirinti", hits.call() == [&"isabet_agir", &"kirinti"], voice_log)

	# Savunma, sekme, parry, sendeleme
	kormos = await _new(34.0, true)
	await _until(kormos.guard.is_guarding, 40)
	_check("  savunmaya gecis sesi", at_start.count(&"savunma_kur") + _sounded(&"savunma_kur") == 1, [at_start, voice_log])
	voice_log.clear()
	_strike(kormos)
	await _frames(8)
	_check("  sekme, ardindan itme; isabet sesi yok", voice_log.filter(func(kind: StringName) -> bool: return kind != &"balta_kaldir") == [&"sekme", &"itme"], voice_log)
	await _until(func() -> bool: return kormos.hit_in() <= 0.12 and Engine.time_scale == 1.0, 60)
	voice_log.clear()
	var audio := player.get_node(^"Parry/Audio") as ParryAudio
	var usual := audio.trial_clashes
	Input.action_press(&"parry")
	await _until(func() -> bool: return kormos.state == Kormos.State.STAGGER, 30)
	_let_go()
	await _frames(1)
	var clash := audio.get_node(^"Clash") as AudioStreamPlayer
	_check("  parry: yeni baltalinin demiri, kanal eski haline doner", clash.stream == KormosYeni.PARRY_SOUND and audio.trial_clashes == usual, [clash.stream.resource_path, audio.trial_clashes.size()])
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
	await _frames(40)
	_check("  parry sonrasi sendeleme, balta yere calmaz", _sounded(&"sendele") == 1 and _sounded(&"balta_yere") == 0, voice_log)


## Çırağın kılıcı yeni baltalıda oyunun isabet sesini çalmaz; eski Körmös'te ve aynı savuruşta ikisinde eskisi gibi
func _others_stay_quiet() -> void:
	var sword := player.get_node(^"SwordSounds") as SwordSounds
	var struck: Array[StringName] = []
	var listening: Array[Array] = []
	for kind: StringName in sword.sounds:
		if kind in [SwordSounds.HIT, SwordSounds.FINISH, SwordSounds.KILL, SwordSounds.BONE, SwordSounds.HELD, SwordSounds.SWING]:
			var note := func(_variant: int, _pitch: float, _level: float) -> void: struck.append(kind)
			sword.sounds[kind].played.connect(note)
			listening.append([sword.sounds[kind].played, note])
	var kormos := await _new(30.0)
	var hp := kormos.hp
	Input.action_press(&"attack")
	await _frames(1)
	Input.action_release(&"attack")
	await _frames(30)
	_check("kilic yeni baltalida: oyunun isabet sesi calmaz, savurma calar", kormos.hp < hp and struck.all(func(kind: StringName) -> bool: return kind == SwordSounds.SWING) and SwordSounds.SWING in struck and _sounded(&"isabet_hafif") == 1, [struck, voice_log])
	kormos = await _new(34.0)
	var old := OLD.instantiate() as Kormos
	old.position = Vector2(424.0, FLOOR)
	world.fight._admit(old)
	old._cooldown = 9.0
	await _frames(3)
	struck.clear()
	Input.action_press(&"attack")
	await _frames(1)
	Input.action_release(&"attack")
	await _frames(30)
	_check("  ayni savurusta eski Kormos da varsa onun sesleri eskisi gibi", old.hp < old.max_hp and struck.count(SwordSounds.HIT) + struck.count(SwordSounds.FINISH) + struck.count(SwordSounds.HELD) == 1, [old.hp, struck])
	for pair: Array in listening:
		(pair[0] as Signal).disconnect(pair[1])


# ---------------- Ölüm ----------------

var beat_log: Array = []                         ## [olay, klibin saniyesi]

func _slay(kormos: KormosYeni, direction: float = 1.0) -> KormosYeniDeath:
	voice_log.clear()
	beat_log.clear()
	kormos.hp = 1
	kormos.take_hit(HitData.create(999, direction, 0.0, player.global_position.x))
	var death := _picture(kormos).death
	if death:
		death.beat.connect(func(name: StringName) -> void: beat_log.append([name, death.time]))
	return death


func _dies() -> void:
	var sheet := (load("res://assets/character/kormos_yeni/death.png") as Texture2D).get_image()
	var low := 0
	for i in 46:
		var used := sheet.get_region(Rect2i((i % 8) * 687, (i / 8) * 428, 687, 428)).get_used_rect()
		low = maxi(low, used.end.y - 421)
	_check("olum sayfasi: hicbir karede zeminin altina inen parca yok (en cok %.1f birim)" % (low * 0.125), low <= 8, low)
	var clip := load("res://data/enemies/kormos_yeni_death.tres") as TimedClip
	_check("  klip 46 kare, 1,64 sn", clip.durations.size() == 46 and absf(clip.length() - 1.64) < 0.001, [clip.durations.size(), clip.length()])
	var kormos := await _new(34.0)
	var death := _slay(kormos)
	_check("olum: klip oynar, govde gorunusu yerini ona birakir", kormos.dead and death != null and not kormos.visual.figure.visible)
	await _frames(2)
	_check("  govde carpismaz, vurus yemez, baltasi vurmaz", kormos.collision_layer == 0 and not kormos.hurtbox.active and not kormos.axe.monitoring, [kormos.collision_layer, kormos.hurtbox.active, kormos.axe.monitoring])
	var hp := player.health.hp
	Input.action_press(&"move_right")
	await _frames(30)
	_let_go()
	_check("  cirak yigin yerinden gecer, can yemez", player.global_position.x > 434.0 and player.health.hp == hp, player.global_position.x)
	var id := kormos.get_instance_id()
	await _until(func() -> bool: return not is_instance_id_valid(id), 200)
	var names: Array = beat_log.map(func(beat: Array) -> StringName: return beat[0])
	_check("  olaylar sirayla: vurus, agir cekim basi, kirilma, sonu, dokulme x2, kul", names == [&"slow_from", &"crack", &"slow_to", &"scatter", &"settle", &"ash"] or names == [&"hit", &"slow_from", &"crack", &"slow_to", &"scatter", &"settle", &"ash"], names)
	var at := {}
	for beat: Array in beat_log:
		at[beat[0]] = beat[1]
	_check("  anlar: .33-.62 agir cekim, kul 1,64'te", at.has(&"ash") and absf(at[&"slow_from"] - 0.33) < 0.02 and absf(at[&"slow_to"] - 0.62) < 0.02 and absf(at[&"ash"] - 1.64) < 0.03, at)
	_check("  sesler: vurus, kirilma, dokulme 1-2, kul birer kez; isabet sesi yok", [&"olum_vurus", &"olum_kirilma", &"olum_dokulme_1", &"olum_dokulme_2", &"dusman_kul"].all(func(kind: StringName) -> bool: return _sounded(kind) == 1) and _sounded(&"isabet_hafif") + _sounded(&"isabet_agir") == 0, voice_log)
	_check("  govde silinir", not is_instance_valid(kormos))

	# Havada ölen: klip yere iner
	kormos = await _new(34.0)
	kormos.position = Vector2(434.0, FLOOR - 40.0)
	await get_tree().physics_frame
	death = _slay(kormos)
	await _frames(40)
	_check("havada olen: yigin yere iner", is_instance_valid(death) and absf(death.body.position.y - FLOOR) < 0.5, death.body.position.y if is_instance_valid(death) else -1.0)

	# Baltası saplıyken ölen de aynı klip
	kormos = await _new(30.0)
	player.place_at(Vector2(200.0, FLOOR))
	kormos._enter(Kormos.State.RAISE)
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK, 70)
	death = _slay(kormos, -1.0)
	_check("balta sapliyken olen: ayni klip", death != null and _sounded(&"balta_yere") == 0)
	await _frames(150)

	# Üçü aynı karede
	kormos = await _new(34.0)
	var three: Array[KormosYeni] = [kormos, _add(450.0, false), _add(470.0, false)]
	await _frames(3)
	for one: KormosYeni in three:
		one.hp = 1
	var began := Time.get_ticks_usec()
	for one: KormosYeni in three:
		one.take_hit(HitData.create(999, 1.0, 0.0, player.global_position.x))
	var cost := (Time.get_ticks_usec() - began) / 1000.0
	_check("  ucu birden olunce ucunun de klibi (olum karesi %.1f ms islemci)" % cost, three.all(func(one: KormosYeni) -> bool: return _picture(one).death != null) and cost < 16.0, cost)
	await _frames(150)


## Yığın duvara saplanmaz, havada durmaz: düz odanın duvarı, ince basamak ve boşluk kenarı
func _dies_near_edges() -> void:
	var probe := await _new(34.0)
	var space := probe.get_world_2d().direct_space_state
	var right := 700.0
	var query := PhysicsPointQueryParameters2D.new()
	query.collision_mask = probe.collision_mask
	for i in 400:
		query.position = Vector2(right + 4.0, FLOOR - 8.0)
		if not space.intersect_point(query, 1).is_empty():
			break
		right += 4.0
	for side: float in [1.0, -1.0]:
		var kormos := await _new(34.0)
		kormos.position = Vector2(right - 8.0, FLOOR)
		player.place_at(Vector2(right - 80.0, FLOOR))
		kormos.visual.scale.x = side
		await get_tree().physics_frame
		var death := _slay(kormos)
		await _frames(100)
		_within("duvar dibinde (yon %d)" % int(side), death, right - 200.0, right + 4.0)
	# İnce basamak (48 birim) ve geniş basamağın ucu; ikisi de havada, altı boş
	for case: Array in [["ince basamakta", 48.0, 0.0], ["bosluk kenarinda", 200.0, 96.0]]:
		var ledge := StaticBody2D.new()
		ledge.collision_layer = 1
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(case[1], 8.0)
		shape.shape = box
		ledge.add_child(shape)
		ledge.position = Vector2(300.0, FLOOR - 76.0)
		add_child(ledge)
		var kormos := await _new(34.0)
		kormos.position = Vector2(300.0 + case[2], FLOOR - 80.0)
		kormos.velocity = Vector2.ZERO
		await get_tree().physics_frame
		await get_tree().physics_frame
		var death := _slay(kormos)
		await _frames(100)
		_within(case[0], death, 300.0 - case[1] / 2.0 - 4.0, 300.0 + case[1] / 2.0 + 4.0)
		ledge.free()
		await _frames(30)


## Klip sürerken: görünen yığın [low, high] içinde kalır, yerde duran kül de; yığın basamak hizasında durur
func _within(where: String, death: KormosYeniDeath, low: float, high: float) -> void:
	if not is_instance_valid(death):
		_check(where + ": klip erken bitti", false)
		return
	var from := maxf(death.support.x, death.body.position.x + death.extent.x)
	var to := minf(death.support.y, death.body.position.x + death.extent.y)
	_check("%s: gorunen yigin zeminin ustunde ve duvarsiz (%.0f..%.0f, kayma %.0f)" % [where, from, to, death.shift],
			death.support.x >= low and death.support.y <= high and to - from > 8.0 and absf(death.body.position.y - death.floor_y) < 0.5, [death.support, from, to, death.floor_y])
	var hanging := death.ash._grains.filter(func(grain: AshDissolve.Grain) -> bool: return grain.resting and (grain.position.x < low or grain.position.x > high)).size()
	_check("  kul havada yigilmaz", hanging == 0 and death.ash.grain_count() > 0, [hanging, death.ash.grain_count()])


# ---------------- Fark etme ve göz ----------------

## Devriyede, oyuncuyu görmemiş baltalı (dalgayla gelen değil): oyuncu uzakta
func _unaware(x: float) -> KormosYeni:
	var kormos := await _new(140.0)
	kormos.free()
	player.place_at(Vector2(40.0, FLOOR))
	kormos = NEW.instantiate() as KormosYeni
	kormos.stats = world.fight._tempo.tuned(kormos.stats)
	world.fight._power.prepare(kormos)
	kormos.attack_gate = world.fight._may_attack
	kormos.guard_rules = null
	kormos.position = Vector2(x, FLOOR)
	world.fight._admit(kormos, false)
	var voice := kormos.get_node(^"Sounds") as KormosYeniSounds
	for kind: StringName in voice.sounds:
		voice.sounds[kind].played.connect(func(_variant: int, _pitch: float, _level: float) -> void: voice_log.append(kind))
	await _frames(10)
	voice_log.clear()
	return kormos


func _noticing(kormos: KormosYeni) -> bool:
	return kormos.awareness.state == EnemyAwareness.State.NOTICE


func _notices() -> void:
	var clip := load("res://data/enemies/kormos_yeni_notice.tres") as TimedClip
	var kormos := await _unaware(600.0)
	_check("fark etme klibi 9 kare, .30 sn = notice_time (uzamadi)", clip.durations.size() == 9 and absf(clip.length() - 0.3) < 0.001 and is_equal_approx(kormos.stats.awareness.notice_time, 0.3), [clip.durations.size(), clip.length(), kormos.stats.awareness.notice_time])
	var picture := _picture(kormos)
	var dark := true
	for i in 30:
		await _frames(1)
		dark = dark and picture.eye_level() == 0.0 and not picture.eyes_lit()
	_check("devriye: goz karanlik", dark and kormos.awareness.state == EnemyAwareness.State.PATROL, [picture.eye_level(), kormos.awareness.state])
	player.place_at(Vector2(kormos.global_position.x - 150.0, FLOOR))
	kormos.awareness.look = -1.0
	kormos.awareness._patrol.side = -1.0
	await _until(func() -> bool: return _noticing(kormos), 120)
	var seen: Array = []                          # [kare no, goz, poz, kare]
	var lifted := 0.0
	var frames := 0
	while _noticing(kormos) and frames < 40:
		await get_tree().process_frame
		lifted = maxf(lifted, absf(picture.position.y))
		seen.append([frames, picture.eye_level(), _shown(kormos), (picture.notice_pose.get_node(^"Body") as Sprite2D).frame])
		await get_tree().physics_frame
		frames += 1
	var poses: Array = seen.map(func(row: Array) -> String: return row[2])
	var shown_frames: Array = []
	for row: Array in seen:
		if row[2] == "Notice" and row[3] not in shown_frames:
			shown_frames.append(row[3])
	_check("  .30 sn kendi kareleri (%d fizik karesi), sirayla" % frames, frames >= 17 and frames <= 20 and poses.count("Notice") >= frames - 2 and shown_frames.size() >= 8, [frames, shown_frames])
	_check("  goz .075'te yanar, .135'te tam", seen.size() > 12 and seen[3][1] == 0.0 and seen[6][1] > 0.0 and seen.any(func(row: Array) -> bool: return row[1] >= 0.97) and seen[-1][1] > 0.6 and seen[-1][1] < 0.85, seen.map(func(row: Array) -> float: return snappedf(row[1], 0.01)))
	_check("  eski 2 birimlik ziplama yok", lifted == 0.0, lifted)
	_check("  ses savunma_kur bir kez", _sounded(&"savunma_kur") == 1, voice_log)
	_check("  kisik ya da parlayan goz uyari sayilmaz", not picture.eyes_lit())
	await _until(func() -> bool: return kormos.velocity.x != 0.0, 10)
	await get_tree().process_frame
	var first := (picture.walk_figure.get_node(^"Body") as Sprite2D).frame
	_check("  sonra kosu, 189. kareden (dizin 4)", picture.is_running and _shown(kormos) == "Walk" and first >= 4 and first <= 5, [_shown(kormos), first])
	await _frames(20)
	await get_tree().process_frame
	_check("  kosarken goz kisik (.6)", absf(picture.eye_level() - 0.6) < 0.001, picture.eye_level())

	# Oyuncu dibindeyse kosusuz saldiriya gecer
	kormos = await _unaware(600.0)
	player.place_at(Vector2(kormos.global_position.x - 30.0, FLOOR))
	await _until(func() -> bool: return _noticing(kormos), 120)
	_check("  arkasi donukken yaninda belirene doner", kormos.facing == -1.0 or kormos.awareness.look == -1.0, [kormos.facing, kormos.awareness.look])
	var ran := false
	for i in 40:
		await _frames(1)
		ran = ran or _shown(kormos) == "Walk"
		if kormos.state == Kormos.State.RAISE:
			break
	_check("  dibindeyse kosmadan balta kaldirir", kormos.state == Kormos.State.RAISE and not ran, [kormos.state, ran])
	await get_tree().process_frame
	_check("  balta kalkinca goz TAM ve uyari sayilir", _picture(kormos).eyes_lit() and absf(_picture(kormos).eye_level() - 1.0) < 0.001, _picture(kormos).eye_level())

	# Fark ederken vurulan irkilir
	kormos = await _unaware(600.0)
	player.place_at(Vector2(kormos.global_position.x - 150.0, FLOOR))
	kormos.awareness.look = -1.0
	kormos.awareness._patrol.side = -1.0
	await _until(func() -> bool: return _noticing(kormos), 120)
	await _frames(3)
	_strike(kormos)
	await get_tree().process_frame
	_check("  fark ederken vurulursa olagan vurus yeme", _shown(kormos) == "Hurt" and not _noticing(kormos), _shown(kormos))


func _eyes() -> void:
	var map := load("res://data/enemies/kormos_yeni_eyes.tres") as EyeGlowMap
	var wrong: Array = []
	for name: StringName in [&"stance", &"walk", &"run", &"attack", &"hurt", &"reel", &"guard", &"notice", &"death"]:
		var frames: PackedInt32Array = map.sheets[name]
		var covered: Array = range(frames.size()).filter(func(i: int) -> bool: return frames[i] < 0)
		var expected: Array = {&"attack": [8, 9, 15, 16], &"reel": [3], &"death": range(10, 46)}.get(name, [])
		if covered != expected or frames.size() != {&"stance": 1, &"walk": 40, &"run": 24, &"attack": 40, &"hurt": 18, &"reel": 27, &"guard": 22, &"notice": 9, &"death": 46}[name]:
			wrong.append([name, frames.size(), covered])
	_check("goz atlasi: her hareketin her karesi; ortulu yalniz vurus 28-30-41-43, parry2 25; olumde ilk 10", wrong.is_empty() and map.places.size() > 150, wrong)

	# İki yönde de gözün yeri baş hizasında, baktığı yanda
	var off: Array = []
	for side: float in [-1.0, 1.0]:
		var kormos := await _new(150.0)
		kormos.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
		kormos._data = kormos._data.duplicate()
		kormos._data.walk_speed = 0.0
		player.place_at(Vector2(kormos.global_position.x + side * 150.0, FLOOR))
		await _frames(30)
		await get_tree().process_frame
		var picture := _picture(kormos)
		var at := picture.eye.global_position - kormos.global_position
		if not picture.eye.visible or signf(at.x) != side or at.y > -30.0 or at.y < -48.0:
			off.append([side, picture.eye.visible, at, kormos.facing])
	_check("goz iki yonde de bas hizasinda ve baktigi yanda", off.is_empty(), off)

	var kormos := await _new(30.0)
	var picture := _picture(kormos)
	await _frames(30)
	await get_tree().process_frame
	_check("goz ayri katman: govdenin boyasini paylasmaz", picture.eye.material != picture.body_material() and (picture.eye.material as ShaderMaterial).shader.resource_path.ends_with("eye_glow.gdshader"))
	_strike(kormos)
	await get_tree().process_frame
	_check("  beyaz parlamada ve irkilirken kisik, kaybolmaz", picture.eye.visible and absf(picture.eye_level() - 0.6) < 0.001 and float(picture.body_material().get_shader_parameter(&"overlay_amount")) > 0.0, picture.eye_level())

	kormos = await _new(30.0)
	picture = _picture(kormos)
	await _frames(20)
	kormos._cooldown = 0.0
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE, 30)
	await get_tree().process_frame
	var burst := float((picture.eye.material as ShaderMaterial).get_shader_parameter(&"burst"))
	_check("  kalkarken yeniden parlar, TAM", picture.eyes_lit() and picture.eye_level() == 1.0 and burst > 0.9, [picture.eye_level(), burst])
	var hidden: Array = []
	var weak: Array = []
	while kormos.state == Kormos.State.RAISE or kormos.state == Kormos.State.HOLD:
		await get_tree().physics_frame                        # bu anda gövde karesi ile göz aynı tikten
		var frame := (picture.attack_figure.get_node(^"Body") as Sprite2D).frame
		if not picture.eye.visible:
			if frame not in hidden:
				hidden.append(frame)
		elif picture.eye_level() != 1.0:
			weak.append([frame, picture.eye_level()])
	_check("  kaldirma ve tutma boyunca TAM; yalniz ortulu karelerde gorunmez", weak.is_empty() and hidden == [8, 9, 15, 16], [hidden, weak])
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK, 70)
	await get_tree().process_frame
	_check("  sapliyken kisik", not picture.eyes_lit() and absf(picture.eye_level() - 0.6) < 0.001, picture.eye_level())

	kormos = await _new(30.0)
	picture = _picture(kormos)
	kormos._cooldown = 0.0
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD, 60)
	await _until(func() -> bool: return kormos.hit_in() <= 0.1, 30)
	Input.action_press(&"parry")
	await _until(func() -> bool: return kormos.state == Kormos.State.STAGGER, 30)
	_let_go()
	await get_tree().process_frame
	_check("  parry donmasinda goz kisik, kaybolmaz", picture.eye.visible and not picture.eyes_lit() and absf(picture.eye_level() - 0.6) < 0.001 and Engine.time_scale == 0.0, [picture.eye_level(), Engine.time_scale])

	kormos = await _new(34.0, true)
	picture = _picture(kormos)
	await _until(kormos.guard.is_guarding, 40)
	await _frames(20)
	await get_tree().process_frame
	_check("  savunma durusunda kisik", _shown(kormos) == "Guard" and absf(picture.eye_level() - 0.6) < 0.001, [_shown(kormos), picture.eye_level()])
	_strike(kormos)
	await _until(func() -> bool: return Engine.time_scale == 1.0, 30)
	await _frames(2)
	await get_tree().process_frame
	_check("  sekmeden sonraki karsilik: itmede parlar, TAM", picture.eyes_lit() and picture.eye_level() == 1.0, [picture.eye_level(), _shown(kormos)])

	# Unutunca söner
	kormos = await _new(200.0)
	picture = _picture(kormos)
	kormos._data = kormos._data.duplicate()
	kormos._data.walk_speed = 0.0
	await _frames(40)
	player.place_at(Vector2(40.0, FLOOR))
	kormos.awareness._always = false
	kormos.awareness.look = 1.0
	kormos.awareness._patrol.begin(kormos.global_position.x, 1.0)
	kormos.awareness.state = EnemyAwareness.State.PATROL
	await _frames(9)
	await get_tree().process_frame
	var half := picture.eye_level()
	await _frames(14)
	await get_tree().process_frame
	_check("  unutup devriyeye donunce .3 sn'de soner", half > 0.15 and half < 0.45 and picture.eye_level() == 0.0, [half, picture.eye_level()])

	# Ölüm: ilk 10 karede söner; devriyede öldürülen zaten karanlık
	kormos = await _new(30.0)
	kormos._cooldown = 0.0
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE, 30)
	await get_tree().process_frame
	var death := _slay(kormos)
	var levels: Array = []
	for i in 26:
		await _frames(1)
		levels.append(snappedf(death.eye_level(), 0.01))
	_check("  olumde ilk 10 karede soner", levels[0] >= 0.9 and levels[-1] == 0.0 and levels == _sorted_down(levels), levels)
	await _frames(150)
	kormos = await _unaware(600.0)
	death = _slay(kormos)
	await _frames(2)
	_check("  devriyede olenin gozu hic yanmaz", death.eye_level() == 0.0, death.eye_level())
	await _frames(150)


func _sorted_down(values: Array) -> Array:
	var out := values.duplicate()
	out.sort()
	out.reverse()
	return out


## Eski Körmös'ün sesi aynı: kılıç isabeti, balta yere, parry çarpması
func _old_sounds_same() -> void:
	var heavy := world.tweaks.sounds as HeavySounds
	var sword := player.get_node(^"SwordSounds") as SwordSounds
	var audio := player.get_node(^"Parry/Audio") as ParryAudio
	var log: Array[StringName] = []
	var listening: Array[Array] = []
	var listen := func(sound: VariedSound, kind: StringName) -> void:
		var note := func(_variant: int, _pitch: float, _level: float) -> void: log.append(kind)
		sound.played.connect(note)
		listening.append([sound.played, note])
	listen.call(heavy.sounds[HeavySounds.AXE], HeavySounds.AXE)
	for kind: StringName in [SwordSounds.HIT, SwordSounds.FINISH, SwordSounds.BONE, SwordSounds.HELD]:
		if sword.sounds.has(kind):
			listen.call(sword.sounds[kind], kind)
	var probe := await _new(150.0)
	probe.free()
	var old := OLD.instantiate() as Kormos
	old.position = Vector2(430.0, FLOOR)
	world.fight._admit(old)
	old._cooldown = 9.0
	old.hp = HP
	old.max_hp = HP
	await _frames(3)
	log.clear()
	Input.action_press(&"attack")
	await _frames(1)
	Input.action_release(&"attack")
	await _frames(30)
	_check("eski Kormos: kilic isabeti ve kemik sesi eskisi gibi", log.count(SwordSounds.HIT) == 1 and log.count(SwordSounds.BONE) == 1, log)
	await _frames(20)
	log.clear()
	player.place_at(Vector2(200.0, FLOOR))
	old._enter(Kormos.State.RAISE)
	await _until(func() -> bool: return old.state == Kormos.State.STUCK, 70)
	await _frames(3)
	_check("  balta yere sesi eskisi gibi", log.count(HeavySounds.AXE) == 1, log)
	await _until(func() -> bool: return old.state == Kormos.State.IDLE or old.state == Kormos.State.WALK, 150)
	player.health.fill()
	player._iframe_timer = 0.0
	player.place_at(Vector2(old.global_position.x - 30.0, FLOOR))
	player.facing = 1.0
	old._cooldown = 0.0
	await _until(func() -> bool: return old.state == Kormos.State.HOLD, 90)
	await _until(func() -> bool: return old.hit_in() <= 0.1, 30)
	Input.action_press(&"parry")
	await _until(func() -> bool: return old.state == Kormos.State.STAGGER, 30)
	_let_go()
	await _frames(1)
	var clash := audio.get_node(^"Clash") as AudioStreamPlayer
	_check("  parry carpmasi eskisi gibi (yeni demir degil)", old.state == Kormos.State.STAGGER and clash.stream != KormosYeni.PARRY_SOUND, clash.stream.resource_path)
	for pair: Array in listening:
		(pair[0] as Signal).disconnect(pair[1])
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)


# ---------------- Deneme odası ----------------

func _trial_room() -> void:
	world.queue_free()
	await _frames(3)
	world = (load(TRIAL) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	var room := world.get_node(^"KormosYeniRoom") as KormosYeniRoom
	var old_switch := world.get_node(^"HUDLayer/TrialSwitch") as Label
	_check("deneme odasi: eski tempo tuslari kapali, tek yazi", not old_switch.visible and old_switch.process_mode == Node.PROCESS_MODE_DISABLED and world.get_node(^"HUDLayer/KormosYeniSwitch") != null)
	var order: Array = []
	var slowest := 1.0
	var slow_waves := 0
	for wave in 3:
		await _until(func() -> bool: return world.fight != null and world.fight.coming() == 0 and not _living().is_empty(), 300)
		await _frames(30)
		order.append(_living().map(func(enemy: Enemy) -> String: return (enemy.get_script() as Script).get_global_name()))
		for enemy: Enemy in _living():
			if enemy is KormosYeni:
				_check("  %d. dalga: baltali savunmali" % (wave + 1), enemy.guard != null)
		for enemy: Enemy in _living():
			player.health.fill()
			enemy.take_hit(HitData.create(999, 1.0, 0.0, enemy.global_position.x))
		for i in 40:
			await get_tree().physics_frame
			slowest = minf(slowest, Engine.time_scale if Engine.time_scale > 0.0 else slowest)
			if room.is_slow and wave < 2:
				slow_waves += 1
	_check("  oda sirasi: 1 baltali, 2 baltali, baltali + yeni okcu", order.size() == 3 and order[0] == ["KormosYeni"] and order[1] == ["KormosYeni", "KormosYeni"]
			and order[2].size() == 2 and "KormosYeni" in order[2] and "KormosArcher" in order[2], order)
	_check("  agir cekim yalniz SON dusmanda", slow_waves == 0 and slowest == KormosYeniRoom.SLOW, [slow_waves, slowest])
	await _until(func() -> bool: return Engine.time_scale == 1.0, 200)
	_check("  sonra oyun hizi geri gelir", Engine.time_scale == 1.0 and not room.is_slow)
	# Yalnız baltalı kalınca: ağır çekim klibin .33-.62 arası; bu sırada basılan tuş yutulmaz
	world.queue_free()
	await _frames(3)
	world = (load(TRIAL) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	room = world.get_node(^"KormosYeniRoom") as KormosYeniRoom
	var death: KormosYeniDeath = null
	for wave in 3:
		await _until(func() -> bool: return world.fight != null and world.fight.coming() == 0 and not _living().is_empty(), 300)
		await _frames(30)
		var rest := _living()
		rest.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a is KormosArcher and not b is KormosArcher)
		for enemy: Enemy in rest:
			player.health.fill()
			enemy.take_hit(HitData.create(999, 1.0, 0.0, enemy.global_position.x))
			if wave == 2 and enemy is KormosYeni:
				death = (enemy.visual as KormosVisualYeni).death
			await _frames(30)
		if wave < 2:
			await _frames(30)
	_check("son dusen baltali: agir cekim klipte", death != null, death)
	if death == null:
		return
	room._resume()
	world.queue_free()
	await _frames(3)
	world = (load(TRIAL) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	room = world.get_node(^"KormosYeniRoom") as KormosYeniRoom
	await _until(func() -> bool: return world.fight != null and world.fight.coming() == 0 and not _living().is_empty(), 300)
	await _frames(30)
	var last := _living()[0] as KormosYeni
	last.take_hit(HitData.create(999, 1.0, 0.0, last.global_position.x))
	death = (last.visual as KormosVisualYeni).death
	room._last = death                     # ilk dalgada yalnız o var: odanın son düşmanıymış gibi izle
	var slow_at := -1.0
	var fast_at := -1.0
	var jumped := false
	for i in 200:
		await get_tree().physics_frame
		if not is_instance_valid(death):
			break
		if slow_at < 0.0 and room.is_slow:
			slow_at = death.time
			Input.action_press(&"jump")
			await get_tree().physics_frame
			await get_tree().physics_frame
			Input.action_release(&"jump")
			jumped = player.velocity.y < -50.0
		if slow_at >= 0.0 and fast_at < 0.0 and not room.is_slow:
			fast_at = death.time
	_check("  klipte .33'te yavaslar, .62'de duzelir", absf(slow_at - 0.33) < 0.03 and absf(fast_at - 0.62) < 0.03 and Engine.time_scale == 1.0, [slow_at, fast_at])
	_check("  agir cekimde basilan zipla yutulmaz", jumped, player.velocity.y)
