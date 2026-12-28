class_name KormosYeni
extends Kormos
## Yeni baltalı (DENEME, yalnız deneme odası): davranışı, canı, hasarı ve süreleri Körmös'ünkü; görünüşü (KormosVisualYeni),
## savunması (kendi GuardRules'u), sesleri (KormosYeniSounds) ve ölümü ayrı. Eski Körmös, Baş Körmös ve ana oyun bunu görmez.

const HEAVY_TIMES: Array[float] = [0.3, 0.6]           ## Ağır sersemliğin denenen iki süresi (sn); deneme tuşu arada gidip gelir

const PARRY_SOUND: AudioStream = preload("res://assets/audio/kormos_yeni/parry.wav")

static var heavy_stagger: float = HEAVY_TIMES[0]       ## Oda baştan kurulsa da seçim kalır

@export var guard_rules: GuardRules

var _picture: KormosVisualYeni

@onready var _voice: KormosYeniSounds = $Sounds


func _ready() -> void:
	stats = stats.duplicate() as EnemyStats                # süre denemesi öteki odaların verisine işlemesin
	_data = stats as KormosStats
	if guard == null and guard_rules and guard_rules.is_on:
		arm(guard_rules)
	super()
	_picture = visual as KormosVisualYeni
	_picture.watch(self)
	_voice.watch(self, _picture)
	set_heavy_stagger(heavy_stagger)


func arm(rules: GuardRules) -> void:
	guard = KormosGuardYeni.new(self, rules)
	max_hp = roundi((max_hp if max_hp > 0 else stats.max_hp) * rules.hp_share)


func set_heavy_stagger(time: float) -> void:
	_data.stagger_time = time


func take_hit(hit: HitData) -> void:
	var before := hp
	var was_reeling := _parry != null                     # savunmayı bu vuruş kırdıysa savrulma sendelemenin kendisi
	super(hit)
	if hp >= before:                                       # sekti: kıvılcımı sekmenin
		return
	var strong := hit.crushing or hit.knockback >= _data.stagger_knockback
	if dead:                                               # öldüren vuruşun kıvılcımı ve sesi ölüm klibinde
		return
	_picture.struck(hit.direction, strong)
	_voice.struck(strong)
	if was_reeling:
		_voice.jolted()
	if strong and was_reeling and not dead and state == State.STAGGER and _parry:
		_picture.flung(_data.stagger_time)                 # sendelerken ağır vuruş: ağır savrulma, süre aynı işler


## Çırağın çarpma kanalından bu kez yeni baltalının demiri çalar; ses çalınınca kanal eski hâline döner
func parried(by: Node2D, rules: ParrySettings) -> void:
	super(by, rules)
	_picture.parry_burst()
	_voice.reeled()
	var audio := by.get_node_or_null(^"Parry/Audio") as ParryAudio
	if audio and audio.trial_clashes != [PARRY_SOUND]:
		var before := audio.trial_clashes
		audio.trial_clashes = [PARRY_SOUND]
		(func() -> void: audio.trial_clashes = before).call_deferred()


## Savunma ağır vuruşla (ya da karşılığı parry'lenerek) kırıldı: parry yemenin savrulması
func _lie_open() -> void:
	_enter(State.STAGGER)
	_parry = guard.rules.open_feel
	_timer = guard.rules.open_time
	_picture.broken(_timer)
	_voice.reeled()


## Eski 2 birimlik irkilme zıplaması yok: fark etmenin kendi kareleri var (KormosVisualYeni)
func _show_startle() -> void:
	pass


## Yere çakışın rastgele kırıkları yerine hep kendi ölüm klibi. Klip oynarken gövdesi çarpışmaz, baltası vurmaz
func _die() -> void:
	shatters = Callable()
	collision_layer = 0
	axe.set_deferred(&"monitoring", false)
	super()
