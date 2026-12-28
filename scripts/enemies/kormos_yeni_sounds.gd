class_name KormosYeniSounds
extends Node
## Yeni baltalının sesleri (kullanıcının videolarından kesildi, assets/audio/kormos_yeni). Körmös, savunması, görünüşü ve ölümü
## yalnız haber verir; ne zaman, ne kadar gür ve nereden çalacağına burası karar verir. Eski Körmös bunu görmez; çırağın
## savurması kendi sesi. Gecikmeler oyunun saatiyle: ağır çekimde ses geç gelir, kendisi yavaşlamaz.

const FOLDER := "res://assets/audio/kormos_yeni"
const ASH_FOLDER := "res://assets/audio/heavy"          ## Yığın erirken oyunun kendi kül sesi
const MOST_VARIANTS := 6
const PAN := 0.5
const SWING_LEAD := 0.1                        ## balta_savur isabetten bu kadar önce (sn)
const PUSH_DELAY := 0.06                       ## itme sekmeden bu kadar sonra (dinletideki aralık)
const DEBRIS_DELAY := 0.8                      ## Ağır isabetin kırıntısı yere düşer
const SCUFF_DELAY := 0.35                      ## Savrulurken ayak sürür
const JOLT_DELAY := 0.14
const NOTICE_DELAY := 0.065                    ## Fark etmenin sesi (savunma_kur), göz yanarken
const SCUFF_GAP := 0.3                         ## İki sendeleme sesi arasında en az

@export var specs: Array[SoundSpec] = []

var sounds: Dictionary[StringName, VariedSound] = {}

var _kormos: Kormos
var _queue: Array = []                         ## [kalan sn, ses]
var _swung: bool = true
var _struck_floor: bool = true
var _previous: Kormos.State = Kormos.State.IDLE
var _scuffed: float = 0.0


func _ready() -> void:
	process_physics_priority = 3               # oyuncudan ve düşmandan sonra: o karede parry tuttu mu bellidir
	for spec: SoundSpec in specs:
		var sound := VariedSound.new()
		sound.name = String(spec.kind)
		sound.variants = _files(spec.kind)
		sound.volume_db = spec.volume_db
		sound.pitch_spread = spec.pitch_spread
		sound.volume_spread = spec.volume_spread
		sound.voices = spec.voices
		add_child(sound)
		sounds[spec.kind] = sound


func watch(kormos: Kormos, picture: KormosVisualYeni) -> void:
	_kormos = kormos
	kormos.state_changed.connect(_on_state_changed)
	picture.stepped.connect(func(running: bool) -> void: play(&"adim_kosu" if running else &"adim_yuru"))
	picture.dying.connect(_on_dying)
	if kormos.awareness:
		kormos.awareness.startled.connect(func() -> void: _later(NOTICE_DELAY, &"savunma_kur"))
	if kormos.guard:
		kormos.guard.stance_changed.connect(func(up: bool) -> void:
			if up:
				play(&"savunma_kur"))
		kormos.guard.bounced.connect(func(_hit: HitData) -> void:
			play(&"sekme")
			_later(PUSH_DELAY, &"itme"))


func play(kind: StringName) -> void:
	var sound: VariedSound = sounds.get(kind)
	if sound and _kormos:
		sound.play_from(_kormos.global_position, PAN)


## Canını götüren, öldürmeyen vuruş
func struck(strong: bool) -> void:
	play(&"isabet_agir" if strong else &"isabet_hafif")
	if strong:
		_later(DEBRIS_DELAY, &"kirinti")


## Parry'lendi ya da savunması kırıldı: savrulur
func reeled() -> void:
	_later(SCUFF_DELAY, &"sendele")


## Sendelerken vuruldu
func jolted() -> void:
	if _scuffed <= 0.0:
		_later(JOLT_DELAY, &"sendele")


func _on_state_changed(state: Kormos.State) -> void:
	match state:
		Kormos.State.RAISE:
			play(&"balta_kaldir")
			_swung = false
		Kormos.State.STRIKE:
			_struck_floor = false
		Kormos.State.PULL:
			if _previous == Kormos.State.STUCK:
				play(&"balta_sok")
		Kormos.State.STAGGER:
			_swung = true
			_struck_floor = true
			_queue = _queue.filter(func(entry: Array) -> bool: return entry[1] != &"balta_yere")    # karşılandı: yere değmedi
	_previous = state


func _physics_process(delta: float) -> void:
	_scuffed -= delta
	for i in range(_queue.size() - 1, -1, -1):
		_queue[i][0] -= delta
		if _queue[i][0] <= TimedClip.TOLERANCE:
			play(_queue[i][1])
			_queue.remove_at(i)
	if _kormos == null or _kormos.dead:
		return
	if not _swung and _kormos.state == Kormos.State.HOLD and _kormos.hit_in() <= SWING_LEAD:
		_swung = true
		play(&"balta_savur")
	# İlk STRIKE karesi yalnız karşılanabilir; balta yere sonraki karede değer (HeavySounds ile aynı kural)
	if not _struck_floor and _kormos.state == Kormos.State.STRIKE and _kormos.hit_in() == 0.0 and _previous == Kormos.State.STRIKE:
		_struck_floor = true
		_later(delta, &"balta_yere")


func _on_dying(death: KormosYeniDeath) -> void:
	_queue.clear()
	var place := _kormos.global_position
	death.beat.connect(func(name: StringName) -> void:
		var kind: StringName = {&"hit": &"olum_vurus", &"crack": &"olum_kirilma", &"scatter": &"olum_dokulme_1", &"settle": &"olum_dokulme_2", &"ash": &"dusman_kul"}.get(name, &"")
		if sounds.has(kind):
			sounds[kind].play_from(place, PAN))


func _later(delay: float, kind: StringName) -> void:
	if kind == &"sendele":
		_scuffed = SCUFF_GAP
	_queue.append([delay, kind])


func _files(kind: StringName) -> Array:
	var folder := ASH_FOLDER if kind == &"dusman_kul" else FOLDER
	var found := []
	if ResourceLoader.exists("%s/%s.wav" % [folder, kind]):
		found.append(load("%s/%s.wav" % [folder, kind]))
	for i in range(1, MOST_VARIANTS + 1):
		var path := "%s/%s_%d.wav" % [folder, kind, i]
		if ResourceLoader.exists(path):
			found.append(load(path))
	return found
