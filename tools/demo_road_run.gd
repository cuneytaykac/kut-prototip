extends "res://tools/demo_road.gd"
## Karışık koşunun baştan sona filmi, oyun hızında, kesme ve ölüm kurgusu yok (tools/film_gizli.ps1, ayrı kullanıcı klasörü):
## ana menü → ev ocağı → iniş → sekiz oda (iki bozkır odası, kolay oba, zor oba, ara ocak, kolay kurgan, zor kurgan, boss alanı)
## → bitiş ekranı → E ile ev ocağı.
## -Sahne res://tools/demo_road_run.tscn -Ek "<tohum> <kolay oba> <zor oba> <kolay kurgan> <zor kurgan>"
## (yazılmazsa Camp2_Alleys, Camp4_Square, Barrow2_Roof, Barrow4_Great).
## İlk koşu öğretme sırasıyla geldiği için betik kendi (ayrı) kaydına "bir koşu bitti" yazar; yolu da kendi seçer: istenen odaları
## veren ilk tohumu bulur, koşuyu o tohumla dizer. Odaların oynanışı robotun: bozkırı ParkurPlayer, yolu bilinen odaları RoadPlayer,
## Oba 2'yi kusurlu oynatıcı (hepsi usta). Kurgan 4'te mezara, Baş Körmös'ün tepesine iner (RoadPlayer.DETOURS).
## İlk koşunun filmi: -Ek "<tohum> ilk" → kayıt boş kalır, odalar öğretme sırasıyla ve tanıtım dövüşleriyle gelir (RunRoom.first_fight).
## Her gelen düşman olay kütüğüne yazılır: yerinde duruyor, gökten çakıldı, kenardan yürüyerek girdi.
## Çıkış: 0 tamam, 1 süre doldu, 3 oynatıcı öldü ya da istenen yol bulunamadı.

const WANTED: Array[String] = ["Camp2_Alleys", "Camp4_Square", "Barrow2_Roof", "Barrow4_Great"]
const SEEDS := 4000
const FIRST_WORD := "ilk"
const FIRST_WORDS: Dictionary[String, String] = {   ## İlk koşunun filminde odanın üstünde yazan (filmin yazısı, oyunun değil)
	"Steppe1_Fight": "ilk karşılaşma: tek Körmös",
	"Steppe2_TwoPaths": "yalnız Körmös, Okçu yok",
	"Camp1_Pen": "domuz ilk kez, tek başına",
	"Camp4_Square": "Körmösler yürüyerek girer",
	"Barrow1_Twins": "Okçu ilk kez, tek başına",
	"Barrow4_Great": "mezarda Baş Körmös",
	"Steppe_Boss": "boss alanı (boss daha yok)",
}
const KIND_WORDS: Dictionary[String, String] = {"kormos.tscn": "Kormos", "boar.tscn": "domuz", "kormos_archer.tscn": "Okcu", "okcu_yeni.tscn": "Okcu", "kormos_chief.tscn": "Bas Kormos"}

var _wanted: Array[String] = []
var _is_first := false


func _set_up() -> void:
	super()
	var args := OS.get_cmdline_user_args()
	_is_first = args.size() > 1 and args[1] == FIRST_WORD
	_wanted.assign(Array(args).slice(1) if args.size() > 1 and not _is_first else WANTED)
	_dies = false
	_detours = true
	if not _is_first:
		Meta.set_flag(SteppeGame.RUN_ENDED)      # filmin kendi kaydı: bütün duraklar geçilmiş, odalar karışık gelir
		for stop: RunStop in (load("res://data/run/kul_bozkiri.tres") as RunPlan).stops:
			Meta.set_flag(SteppeGame.STOP_PASSED + stop.id)


func _flow() -> void:
	_world.room_changed.connect(_note_arrivals)
	if _is_first:
		_world.load_room(_world.first_room())    # ilk oda yeniden kurulur: gelenler baştan yazılsın
		await _frames(3)
		_note("yol (ilk kosu, ogretme sirasi%s): %s" % ["" if _world.chain.teaching else "; DIKKAT: kayit ilk kosu demiyor", " > ".join(_world.chain.order.map(func(room: RunRoom) -> String: return room.level))])
	elif not await _pick_road():
		_note("SIRA BOZULDU: istenen yol bulunamadi %s" % [_wanted])
		_code = 3
		return
	_world.room_changed.connect(_on_room_changed)
	_world.room_changed.connect(_note_embers)
	_caption_room()
	await _frames(70)
	_plays = true
	_take_room(_world.current_index)
	await _until(func() -> bool: return _died or (is_instance_valid(_game) and _game.end_screen.is_open()), LIMIT)
	_plays = false
	_drop_robot()
	_let_go()
	if _died:
		_note("SIRA BOZULDU: oynatici oldu")
		_code = 3
		return
	_say("Bozkırın sonu · koşu bitti")
	await _until(func() -> bool: return _game.end_screen.takes_keys(), 120)
	await _frames(170)
	await _key(KEY_E)
	await _open_home("Ev ocağı · demirin duruyor: %d" % Meta.iron)
	await _frames(150)


func _caption_room() -> void:
	if not _is_first:
		super()
		return
	var room := _world.chain.current()
	var words: String = FIRST_WORDS.get(room.level, "")
	_say("İlk koşu %d/%d · %s%s" % [_world.chain.place_of(_world.current_index) + 1, _world.chain.size(), _world.chain.title_of(room), "" if words.is_empty() else " · " + words])


## Odaya gelen her düşman: yerinde duran (oda açılırken), gökten çakılan, kenardan yürüyerek giren (olay kütüğü)
func _note_arrivals(_index: int) -> void:
	var fight := _world.fight
	if fight == null:
		return
	var level := _world.loader.level_id(_world.current_index)
	var falling: Array[Enemy] = []
	var born := _ticks
	fight.set_off.connect(func(enemy: Enemy, _time: float) -> void: falling.append(enemy))
	fight.joined.connect(func(enemy: Enemy) -> void:
		var how := "gokten cakildi" if falling.has(enemy) else "yerinde duruyor" if _ticks - born < 6 else "kenardan yuruyerek girdi%s" % (" (EKRANDA BELIRDI)" if RoomFight.is_on_screen(enemy) else "")
		_note("%s: %s %s, x %d (oyuncu x %d)" % [level, KIND_WORDS.get(enemy.scene_file_path.get_file(), "?"), how, enemy.position.x, _world.player.global_position.x]))


## Odanın közü yanık mı geldi, sönük mü; can verince de yazar (olay kütüğü)
func _note_embers(_index: int) -> void:
	await _frames(3)
	for node: Node in get_tree().current_scene.find_children("*", "Ember", true, false):
		var ember := node as Ember
		_note("koz %s geldi (kosuda yanik gelen: %d)" % ["yanik" if ember.is_lit else "sonuk", Ember.lit_this_run()])
		if not ember.given.is_connected(_on_ember_given):
			ember.given.connect(_on_ember_given)


func _on_ember_given(_ember: Ember) -> void:
	_note("koz can verdi, sondu (can %d)" % _world.player.health.hp)


## İstenen odaları veren ilk tohumla koşuyu yeniden dizer, ilk odayı o tohumla kurar
func _pick_road() -> bool:
	var chain := _world.chain
	for run_seed in SEEDS:
		var road := chain.plan.deal(run_seed).map(func(room: RunRoom) -> String: return room.level)
		if _wanted.all(func(level: String) -> bool: return level in road):
			_world.loader.run_seed = run_seed
			chain.deal(run_seed)
			_world.load_room(_world.first_room())
			await _frames(3)
			_note("yol (tohum %d): %s" % [run_seed, " > ".join(road)])
			_note("kozu olan odalar (ilk ikisi yanik gelir): %s" % [chain.order.filter(func(room: RunRoom) -> bool: return room.ember).map(func(room: RunRoom) -> String: return room.level)])
			return true
	return false
