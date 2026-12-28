class_name RoomJump
extends Label
## Geliştiricinin oda atlayıcısı: zincirin odaları arasında gezer, hangi odada olunduğunu sol altta yazar.
## Oyuncu görmez: yalnız scenes/trial/steppe_chain.tscn'de durur, menüden açılan oyunda yoktur.
## PageDown / PageUp: sıradaki / önceki oda · Home: ilk oda · End: son oda. Koşu sürer: can, kıvılcım ve süre olduğu gibi kalır.
## Sahne "-- oda=Steppe_Hearth" ile açılırsa o odadan başlar.

const ARGUMENT := "oda="

@export var trial: SteppeTrial


func _ready() -> void:
	trial.room_changed.connect(_write.unbind(1))
	trial.ready.connect(_open_asked)


## Zincirin place'inci odası (0'dan); uçlarda durur, başa sarmaz. Zaten o odadaysa bir şey yapmaz
func open(place: int) -> void:
	var chain := trial.chain
	var index := chain.level_of(chain.order[clampi(place, 0, chain.size() - 1)])
	if index != trial.current_index:
		trial.load_room(index)


## Adıyla: zincire girmemiş oda da açılır. Öyle oda yoksa false
func open_named(level: String) -> bool:
	var index := trial.chain.level_named(level)
	if index >= 0:
		trial.load_room(index)
	return index >= 0


func _open_asked() -> void:
	for word: String in OS.get_cmdline_user_args():
		if word.begins_with(ARGUMENT) and not open_named(word.trim_prefix(ARGUMENT)):
			push_warning("RoomJump: '%s' adlı oda yok" % word.trim_prefix(ARGUMENT))
	_write()


func _write() -> void:
	var chain := trial.chain
	var room := chain.current()
	var place := "%d/%d  %s" % [chain.place_of(trial.current_index) + 1, chain.size(), chain.title_of(room)] if room else "zincir dışı"
	text = "Oda %s  ·  %s  [PgUp / PgDn]" % [place, trial.loader.level_id(trial.current_index)]


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	var place := trial.chain.place_of(trial.current_index)
	match key.physical_keycode:
		KEY_PAGEDOWN:
			open.call_deferred(place + 1)
		KEY_PAGEUP:
			open.call_deferred(maxi(place, 1) - 1)
		KEY_HOME:
			open.call_deferred(0)
		KEY_END:
			open.call_deferred(trial.chain.size() - 1)
