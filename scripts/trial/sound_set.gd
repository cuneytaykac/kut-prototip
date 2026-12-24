class_name SoundSet
extends RefCounted
## Yalnız test odası: denenecek ses takımı, klasördeki <ad>.wav ve <ad>_<sayı>.wav dosyaları. Diskten okunur, içe aktarma istemez.
## Sayı, çeşidin sırasıdır; olmayan klasör ya da dosya hata değildir: yeri boş kalır.

var streams: Dictionary[StringName, Array] = {}


static func load_from(folder: String) -> SoundSet:
	var loaded := SoundSet.new()
	if not DirAccess.dir_exists_absolute(folder):
		return loaded
	for file: String in DirAccess.get_files_at(folder):
		if file.get_extension().to_lower() != "wav":
			continue
		var stream := AudioStreamWAV.load_from_file(folder.path_join(file))
		if stream:
			stream.resource_name = file.get_basename()   # kayıtlar ve denetim adını yazar
			loaded._add(file.get_basename(), stream)
	return loaded


func _add(title: String, stream: AudioStreamWAV) -> void:
	var kind := _kind_of(title)
	var place := 0 if kind == title else title.get_slice("_", title.get_slice_count("_") - 1).to_int() - 1
	var list: Array = streams.get_or_add(kind, [])
	list.resize(maxi(list.size(), place + 1))
	list[place] = stream


## "savurma_2" → "savurma"
static func _kind_of(title: String) -> StringName:
	var cut := title.rfind("_")
	return StringName(title.left(cut) if cut > 0 and title.substr(cut + 1).to_int() > 0 else title)
