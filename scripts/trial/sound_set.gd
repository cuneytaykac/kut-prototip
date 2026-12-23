class_name SoundSet
extends RefCounted
## Bir ses takımı: klasördeki <ad>.wav ve <ad>_<sayı>.wav dosyaları. Diskten okunur, içe aktarma istemez.
## Olmayan klasör ya da dosya hata değildir: o sesin çeşidi olmaz.

var _streams: Dictionary[StringName, Array] = {}


static func load_from(folder: String) -> SoundSet:
	var loaded := SoundSet.new()
	if not DirAccess.dir_exists_absolute(folder):
		return loaded
	for file: String in DirAccess.get_files_at(folder):
		if file.get_extension().to_lower() != "wav":
			continue
		var stream := AudioStreamWAV.load_from_file(folder.path_join(file))
		if stream:
			stream.resource_name = file.get_basename()
			loaded._add(_kind_of(file.get_basename()), stream)
	return loaded


func streams(kind: StringName) -> Array:
	return _streams.get(kind, [])


func _add(kind: StringName, stream: AudioStreamWAV) -> void:
	if not _streams.has(kind):
		_streams[kind] = []
	_streams[kind].append(stream)


## "savurma_2" → "savurma"
static func _kind_of(title: String) -> StringName:
	var cut := title.rfind("_")
	return StringName(title.left(cut) if cut > 0 and title.substr(cut + 1).is_valid_int() else title)
