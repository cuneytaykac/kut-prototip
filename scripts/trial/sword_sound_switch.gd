class_name SwordSoundSwitch
extends Label
## Yalnız test odası: K kılıç sesi takımlarını sırayla değiştirir, köşede yazar. Sessiz başlar.
## Takımlar klasördeki set_* alt klasörleridir; her basışta diskten yeniden okunur, yeni takım için kod gerekmez.
## F8, F9 ve F10 boş değildir: Godot'nun gömülü oyun görünümünde durdur, duraklat, kare ilerlet.

const SILENT := ""

@export var sounds: SwordSounds
@export_dir var folder: String = "res://art_src/audio/setler"

var current: String = SILENT


func _ready() -> void:
	_show([])


func set_names() -> PackedStringArray:
	var names := PackedStringArray([SILENT])
	if DirAccess.dir_exists_absolute(folder):
		for entry: String in DirAccess.get_directories_at(folder):
			if entry.begins_with("set_"):
				names.append(entry)
	names.sort()
	return names


func choose(title: String) -> void:
	current = title
	var loaded := SoundSet.new() if title == SILENT else SoundSet.load_from(folder.path_join(title))
	sounds.use(loaded)
	_show(SwordSounds.KINDS.filter(func(kind: StringName) -> bool: return loaded.streams(kind).is_empty()))


func _show(missing: Array) -> void:
	var note := ""
	if current != SILENT and missing.size() == SwordSounds.KINDS.size():
		note = " (boş)"
	elif current != SILENT and missing:
		note = " (eksik: %s)" % ", ".join(missing)
	text = "Kılıç sesi: %s%s  [K]" % ["sessiz" if current == SILENT else current, note]


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY_K:
		var names := set_names()
		choose(names[(names.find(current) + 1) % names.size()])
