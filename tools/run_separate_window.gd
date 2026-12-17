@tool
extends EditorScript
## Oyunu editöre gömmeden, kendi penceresinde başlatır.
## Pencere boyutu ve tam ekran ayarlarını denemek için.
## Kullanım: bu dosyayı Betik editöründe aç → Dosya → Çalıştır (Ctrl+Shift+X).


func _run() -> void:
	var args := PackedStringArray(["--path", ProjectSettings.globalize_path("res://")])
	var pid := OS.create_process(OS.get_executable_path(), args)
	print("Oyun ayrı pencerede başlatıldı (pid %d)." % pid)
