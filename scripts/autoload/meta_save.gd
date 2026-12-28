class_name MetaSave
extends Node
## Parça 4.5 — Kalıcı ilerleme (autoload: Meta)
## Oyun kapansa da kalanlar user://meta.json dosyasına yazılır:
##   Kut Özü, bir sonraki koşuya taşınan kıvılcımlar, koşu sayısı,
##   Ocak ağacında açılanlar (4.6) ve hikâye bayrakları (örn. Orman İyesi arındırıldı).
## Koşuya ait olanlar (can, Kara İz, odalar, yanan Ocak'lar, Totemler) burada tutulmaz.
## Kül Bozkırı'nın döngüsü (25 Aralık): demir, ustalık ve Damgalar da buradadır; ölünce hepsi kalır.
## Kuralları burada değil: Mastery, DamgaShelf, FiresideRules.

signal iron_changed(amount: int)
signal mastery_changed(level: int)
signal damgas_changed

const PATH := "user://meta.json"

var kut_essence := 0
var carried_sparks := 0
var run_count := 0
var unlocked: Array[String] = []
var flags: Dictionary = {}
var iron := 0                          ## Demir: kalıcı para
var mastery := 0                       ## Ustalık seviyesi
var damgas_found: Array[String] = []   ## Eldeki Damgaların kimlikleri
var damgas_worn: Array[String] = []    ## Takılı olanlar
var has_damgas := false                ## Damgalar bir kez yazıldı mı; yazılmadıysa başlangıç takımı verilir (DamgaShelf)

## Parça R1: Türkçe düğüm kimliklerinden İngilizceye geçiş tablosu (eski meta.json dosyaları için)
const LEGACY_IDS := {
	"genis_kap": "wide_vessel", "saglam_kap": "sturdy_vessel", "son_nefes": "last_breath",
	"kor_avucu": "ember_palm", "sakin_nefes": "calm_breath", "ari_ates": "pure_fire",
	"ucuncu_yuva": "third_slot", "iye_dostu": "spirit_friend", "dorduncu_yuva": "fourth_slot",
}


func _ready() -> void:
	load_data()


func load_data() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(d) != TYPE_DICTIONARY:
		push_warning("meta.json okunamadı, sıfırdan başlanıyor")
		return
	# Eski (Türkçe) kayıtlardan geçiş: "kut_ozu" anahtarı ve düğüm kimlikleri
	kut_essence = int(d.get("kut_essence", d.get("kut_ozu", 0)))
	carried_sparks = int(d.get("carried_sparks", 0))
	run_count = int(d.get("run_count", 0))
	unlocked = []
	for id: String in d.get("unlocked", []):
		unlocked.append(LEGACY_IDS.get(id, id))
	flags = d.get("flags", {})
	iron = int(d.get("iron", 0))
	mastery = int(d.get("mastery", 0))
	has_damgas = d.has("damgas_found")
	damgas_found.assign(d.get("damgas_found", []))
	damgas_worn.assign(d.get("damgas_worn", []))


func save_data() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		push_error("meta.json yazılamadı")
		return
	var data := {
		"kut_essence": kut_essence,
		"carried_sparks": carried_sparks,
		"run_count": run_count,
		"unlocked": unlocked,
		"flags": flags,
		"iron": iron,
		"mastery": mastery,
	}
	if has_damgas:
		data["damgas_found"] = damgas_found
		data["damgas_worn"] = damgas_worn
	f.store_string(JSON.stringify(data, "\t"))


func add_kut_essence(amount: int) -> void:
	kut_essence += amount
	save_data()
	Events.kut_essence_changed.emit(kut_essence)


func spend_kut_essence(amount: int) -> bool:
	if kut_essence < amount:
		return false
	kut_essence -= amount
	save_data()
	Events.kut_essence_changed.emit(kut_essence)
	return true


func add_iron(amount: int) -> void:
	iron += amount
	save_data()
	iron_changed.emit(iron)


func spend_iron(amount: int) -> bool:
	if iron < amount:
		return false
	iron -= amount
	save_data()
	iron_changed.emit(iron)
	return true


func set_mastery(level: int) -> void:
	mastery = level
	save_data()
	mastery_changed.emit(mastery)


func set_damgas(found: Array[String], worn: Array[String]) -> void:
	damgas_found = found
	damgas_worn = worn
	has_damgas = true
	save_data()
	damgas_changed.emit()


func unlock(id: String) -> void:
	if not id in unlocked:
		unlocked.append(id)
		save_data()


func is_unlocked(id: String) -> bool:
	return id in unlocked


func has_flag(flag: String) -> bool:
	return bool(flags.get(flag, false))


func set_flag(flag: String) -> void:
	flags[flag] = true
	save_data()


func reset_progress() -> void:
	## Ayarlar > İlerlemeyi sıfırla: kalıcı ilerlemenin tamamı silinir
	kut_essence = 0
	carried_sparks = 0
	run_count = 0
	unlocked.clear()
	flags.clear()
	iron = 0
	mastery = 0
	damgas_found = []
	damgas_worn = []
	has_damgas = false
	save_data()
	Events.kut_essence_changed.emit(kut_essence)
	iron_changed.emit(iron)
	mastery_changed.emit(mastery)
	damgas_changed.emit()
