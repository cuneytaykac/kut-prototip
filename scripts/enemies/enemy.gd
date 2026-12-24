class_name Enemy
extends CharacterBody2D
## Düşmanların ortak temeli (Parça 3.6). İstatistikler EnemyStats kaynağından gelir.
## Hurtbox üzerinden vurulur, TargetDetector ile oyuncuyu görür (oyuncuyu kendisi aramaz).
## Ölünce kıvılcım saçar ve Events.enemy_killed yayar (odaya dönünce dirilmesin diye).
## Test odasında "respawns" açıksa 3 sn sonra yeniden doğar.

const SPARK_SCENE := preload("res://scenes/kut_spark.tscn")
const GROUP_ALL := &"enemies"
const STEP_LIMIT := 0.8                    ## Yarım adımı bitirmeye en çok bu kadar süre: duvara dayanan yerinde saymasın

@export var stats: EnemyStats
@export var respawns: bool = false         ## Sadece test odasında açık
@export var respawn_time: float = 3.0

var hp: int
var max_hp: int = 0           ## 0: stats.max_hp. Yükleyici ağaca girmeden önce değiştirebilir (LDtk "Hp")
var dead: bool = false
var spawn_position: Vector2
var base_color: Color
var entity_iid: String = ""   ## LDtk varlık kimliği (yükleyici verir)
var attack_gate: Callable     ## Doluysa hamleye başlamadan sorar: (düşman, isabete kalan süre) → bool (AttackQueue). Boşsa hep serbest
var damage_scale: float = 1.0 ## Yediği her hasarın çarpanı, sonuç tam sayıya yuvarlanır (FightPower). Ana oyunda 1
var awareness: EnemyAwareness ## Devriye, görüş, unutma; stats.awareness doluysa kurulur. Ana oyunda yok
var falling_in: float = INF   ## Gökten iniyor: yere değmesine kalan (SlamEntrance); INF: inmiyor
var shatters: Callable        ## Doluysa ölümünü o gösterir: (düşman) → düşman silinene kadarki Tween (SmashWatch). Boşsa hep _show_death
var _knock_timer: float = 0.0
var _stride: float = 0.0      ## Devriyede süren yürüyüşün hızı
var _finishing: float = 0.0   ## Durması istendi, yarım adımını bu kadardır bitiriyor (sn)

@onready var body: ColorRect = get_node_or_null(^"Body") as ColorRect   ## Renkli kutu; resimli düşmanda yok
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var detector: TargetDetector = $Detector


func _ready() -> void:
	add_to_group(GROUP_ALL)
	if max_hp <= 0:
		max_hp = stats.max_hp
	hp = max_hp
	spawn_position = global_position
	if body:
		base_color = body.color
	hurtbox.hit_received.connect(_receive)
	if stats.awareness:
		awareness = EnemyAwareness.of(self)
		awareness.startled.connect(_show_startle)


## Peşindeki oyuncu. Farkındalığı olan düşman, fark etmediyse ya da unuttuysa boş verir
func target() -> Player:
	return awareness.prey() if awareness else detector.target


## Oyuncunun farkında: savaşıyor
func is_alert() -> bool:
	return awareness == null or awareness.is_fighting()


## Oyuncuyla arasında engel yok
func sees_target() -> bool:
	return awareness == null or awareness.sees


func eye_spot() -> Vector2:
	return global_position + Vector2(0.0, -stats.awareness.eye_height)


## Orayla arasında engel yok. Okçu okunun yolundan bakar: vuramadığı yeri görmesin
func has_line_to(spot: Vector2) -> bool:
	return HitPath.is_free(get_world_2d(), eye_spot(), spot)


## Yarım adımını bitirip durana dek gideceği yol, önce `ahead` kadar gitse (birim). Yürüyen düşman doldurur
func way_to_halt(_ahead: float = 0.0) -> float:
	return 0.0


## Devriyede istenen hız. Durması istenince yarım adımını bitirir
func _stride_to(wanted: float, delta: float) -> float:
	_finishing = _finishing + delta if wanted == 0.0 else 0.0
	if wanted != 0.0 or way_to_halt() == 0.0 or _finishing > STEP_LIMIT or signf(_stride) != awareness.look or awareness.state == EnemyAwareness.State.NOTICE:
		_stride = wanted
	return _stride


## Açığının bitmesine kalan süre (sn), sersemlik de açıktır; 0: açık değil. Açığı olan düşman doldurur
func open_left() -> float:
	return 0.0


## Süren hamlesinin isabetine kalan süre (sn); INF: hamlede değil. Saldıran düşman doldurur
func hit_in() -> float:
	return INF


## hit_in ne kadar yanılabilir (sn): koşan düşmanın varışı oyuncunun yürüyüşüyle oynar
func hit_slack() -> float:
	return 0.0


## Gökten indi: time kadar toparlanır (MountainEntrance). İnebilen düşman doldurur
func land(_time: float) -> void:
	pass


## İndi, toparlanıyor: inişinin darbesi sürebilir (SlamEntrance)
func is_landing() -> bool:
	return false


func _may_attack(lead: float) -> bool:
	return not attack_gate.is_valid() or attack_gate.call(self, lead)


## Saldırı uyarısı (turkuaz) yanıyor. Uyaran düşman doldurur
func is_warning() -> bool:
	return false


## Sıçrama taşından üstüne inilebilir mi (PlayerLeap)
func can_be_leapt_on() -> bool:
	return not dead


func is_open() -> bool:
	return not dead and open_left() > 0.0


func apply_gravity(delta: float) -> void:
	if stats.uses_gravity and not is_on_floor():
		velocity.y = minf(velocity.y + stats.gravity * delta, 400.0)


## Saldırı alanına giren, arada duvar olmayan (HitPath) Hurtbox'lara vuruş gönderir; değdiyse true.
## attacker verilirse vuruş parry ile karşılanabilir
func damage_overlapping(area: Area2D, amount: int, corruption: int = 0, attacker: Enemy = null, parry_only: bool = false) -> bool:
	var touched := false
	for a: Area2D in area.get_overlapping_areas():
		var hb := a as Hurtbox
		if hb and HitPath.is_open(self, hb):
			touched = true
			var hit := HitData.create(amount, signf(hb.global_position.x - global_position.x), 0.0, global_position.x, corruption)
			hit.attacker = attacker
			hit.parry_only = parry_only
			hb.receive_hit(hit)
	return touched


func _receive(hit: HitData) -> void:
	if not hit.keeps_attack:
		take_hit(hit)
		return
	take_burn(hit.damage)
	if not dead:
		_on_hit(hit.direction)


func take_hit(hit: HitData) -> void:
	if dead:
		return
	var damage := hit.damage
	if stats.is_corruption_creature and Loadout.has_totem(&"crack_breaker"):
		damage += 1  # Çatlak Kıran
	hp -= roundi(damage * damage_scale)
	if awareness:
		awareness.wake()
	velocity.x = hit.direction * hit.knockback * stats.knockback_mult
	_knock_timer = 0.12
	_show_hit()
	_on_hit(hit.direction)
	if hp <= 0:
		_die()


## Yanık (Ateş Damgası): yalnız canı eksilir. Hamlesini kesmez, itmez, sersemletmez, parlatmaz
func take_burn(damage: int) -> void:
	if dead:
		return
	hp -= roundi(damage * damage_scale)
	if awareness:
		awareness.wake()
	if hp <= 0:
		var speed := velocity.x
		_die()
		velocity.x = speed                   # koşarken ölen domuz kayarak dağılır


## Görünüş üçlüsü: kutulu düşmanın hâli; resimli düşman kendininkini yazar
func _show_hit() -> void:
	body.color = Color.WHITE
	var tw := create_tween()
	tw.tween_property(body, "color", current_color(), 0.12)


## Fark etti: resmi biraz kalkıp oturur
func _show_startle() -> void:
	var picture := get_node_or_null(^"Visual") as Node2D
	if picture == null:
		return
	var tw := create_tween().set_trans(Tween.TRANS_QUAD)
	tw.tween_property(picture, "position:y", -stats.awareness.startle_height, 0.07).set_ease(Tween.EASE_OUT)
	tw.tween_property(picture, "position:y", 0.0, 0.1).set_ease(Tween.EASE_IN)


## Ölünce görünecek duruşu alır, onu çizen resmi verir (SmashWatch parçalar). Resimli düşman doldurur
func corpse() -> Sprite2D:
	return null


## Dönen tween bitince düşman silinir (respawns kapalıysa)
func _show_death() -> Tween:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	return tw


func _show_alive() -> void:
	body.color = base_color
	modulate.a = 1.0


## Vuruşu karşılandı; karşılanabilen düşman doldurur
func parried(_by: Node2D, _rules: ParrySettings) -> void:
	pass


## Yakınına bir Körmös çakıldı (SlamEntrance) ya da kırılan eşyanın parçaları geldi: itilir, kısa süre sersemler, canı eksilmez.
## Sarsılabilen düşman doldurur; devriyedeki burada uyanır
func shaken(_direction: float, _push: float, _time: float) -> void:
	if awareness:
		awareness.wake()


## Alt sınıflar ihtiyaç duyarsa doldurur
func _on_hit(_dir: float) -> void:
	pass


func _on_respawn() -> void:
	pass


func current_color() -> Color:
	return base_color


func _die() -> void:
	dead = true
	hurtbox.active = false
	velocity = Vector2.ZERO
	_drop_sparks()
	Events.enemy_killed.emit(entity_iid)
	var tw: Tween = shatters.call(self) if shatters.is_valid() else _show_death()
	if not respawns:
		tw.tween_callback(queue_free)
		return
	await get_tree().create_timer(respawn_time).timeout
	global_position = spawn_position
	hp = max_hp
	_show_alive()
	dead = false
	hurtbox.active = true
	_on_respawn()


func _drop_sparks() -> void:
	# Kıvılcımlar yukarı doğru saçılır, sonra yere düşer
	var count := stats.spark_drop + int(Loadout.has_totem(&"spark_apprentice")) + int(Loadout.has_resonance(&"kut"))
	for i in count:
		var sp := SPARK_SCENE.instantiate() as KutSpark
		sp.position = global_position + Vector2(0, -10)
		sp.velocity = Vector2(randf_range(-90.0, 90.0), randf_range(-220.0, -130.0))
		get_parent().add_child.call_deferred(sp)
