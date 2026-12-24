class_name SwordSoundSwitch
extends Label
## Test odası (T) ve bozkır denemesi (U): kılıç, parry ve dash seslerini değiştirir, köşede yazar. Oyunun kendi sesiyle açılır;
## sonra deneme takımları, sonra sessiz. only doluysa yalnız oyununki ve o takımlar.
## Takımlar klasördeki set_* alt klasörleridir; her basışta diskten yeniden okunur, yeni takım için kod gerekmez.
## F8, F9 ve F10 boş değildir: Godot'nun gömülü oyun görünümünde durdur, duraklat, kare ilerlet.

const GAME := "oyundaki"
const SILENT := "sessiz"

@export var player: Player
@export_dir var folder: String = "res://art_src/audio/setler"
@export var pick_key: Key = KEY_T
@export var only: PackedStringArray = []
@export var title: String = "Kılıç sesi"

var current: String = GAME


func _ready() -> void:
	_show([])


func set_names() -> PackedStringArray:
	var names := PackedStringArray()
	if DirAccess.dir_exists_absolute(folder):
		for entry: String in DirAccess.get_directories_at(folder):
			if entry.begins_with("set_") and (only.is_empty() or entry in only):
				names.append(entry)
	names.sort()
	names.insert(0, GAME)
	if only.is_empty():
		names.append(SILENT)
	return names


func choose(name_of_set: String) -> void:
	current = name_of_set
	var sounds := player.get_node("SwordSounds") as SwordSounds
	var streams: Dictionary[StringName, Array] = {}
	match name_of_set:
		GAME:
			streams = sounds.rules.streams()
		SILENT:
			pass
		_:
			streams = SoundSet.load_from(folder.path_join(name_of_set)).streams
	sounds.use(streams)
	(player.get_node("Parry/Audio") as ParryAudio).trial_clashes = streams.get(&"parry", [])
	_show(SwordSounds.KINDS.filter(func(kind: StringName) -> bool: return not streams.has(kind)))


func _show(missing: Array) -> void:
	var note := ""
	if current != SILENT and missing.size() == SwordSounds.KINDS.size():
		note = " (boş)"
	elif current != SILENT and missing:
		note = " (eksik: %s)" % ", ".join(missing)
	text = "%s: %s%s  [%s]" % [title, current, note, OS.get_keycode_string(pick_key)]


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == pick_key:
		var names := set_names()
		choose(names[(names.find(current) + 1) % names.size()])
