@tool
extends EditorScript
## R5 temizliği: eski (taşınmış) script dosyalarını ve kullanılmayan bolum1.ldtk'yi siler.
## Kullanım: bu dosyayı Script editöründe aç → Dosya > Çalıştır (Ctrl+Shift+X). Bir kez çalıştırmak yeterli.

const OLD_FILES: Array[String] = [
	"res://scripts/corruption_pool.gd", "res://scripts/corruption_shade.gd", "res://scripts/detour_altar.gd",
	"res://scripts/detour_door.gd", "res://scripts/enemy.gd", "res://scripts/hearth.gd", "res://scripts/hearth_tree.gd",
	"res://scripts/hud.gd", "res://scripts/kut_spark.gd", "res://scripts/ldtk_world.gd", "res://scripts/lesser_spirit.gd",
	"res://scripts/meta_save.gd", "res://scripts/mist_wolf.gd", "res://scripts/player.gd", "res://scripts/totem_choice.gd",
	"res://scripts/totem_data.gd", "res://scripts/training_dummy.gd",
]


func _run() -> void:
	var removed := 0
	for path: String in OLD_FILES:
		for p: String in [path, path + ".uid"]:
			if FileAccess.file_exists(p):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
				removed += 1
	if FileAccess.file_exists("res://levels/bolum1.ldtk"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("res://levels/bolum1.ldtk"))
		removed += 1
	EditorInterface.get_resource_filesystem().scan()
	print("R5 temizliği: %d dosya silindi." % removed)
