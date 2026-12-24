class_name MainMenu
extends Control
## Ana menü (oyun açılınca ilk ekran): Oyna · Ayarlar · Çıkış.
## Altta kalıcı ilerleme (koşu sayısı, Kut Özü) ve sürüm. Sönük Ocak alevi hafifçe titrer.
## Tasarım: "Ana Menü, Duraklatma ve Ayarlar — Tasarım" tuvali.

const ITEMS: Array[String] = ["Oyna", "Ayarlar", "Çıkış"]
const VERSION := "v0.1 · prototip"

@export_file("*.tscn") var game_scene: String = "res://scenes/game.tscn"
@export var subtitle: String = "Sisli Kayın Ormanı"   ## Başlığın altındaki bölge adı
@export var shows_progress: bool = true                ## Alttaki koşu sayısı ve Kut Özü: eski bölümün kaydı

var sel: int = 0
var _t: float = 0.0
var _settings: SettingsPanel


func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _item_rect(i: int) -> Rect2:
	return Rect2(180, 128 + i * 18, 120, 16)


func _unhandled_input(e: InputEvent) -> void:
	if _settings:
		return
	if e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		for i in ITEMS.size():
			if _item_rect(i).has_point(get_local_mouse_position()):
				sel = i
				if e is InputEventMouseButton:
					_activate()
		return
	if MenuStyle.is_up(e):
		sel = wrapi(sel - 1, 0, ITEMS.size())
	elif MenuStyle.is_down(e):
		sel = wrapi(sel + 1, 0, ITEMS.size())
	elif MenuStyle.is_accept(e):
		get_viewport().set_input_as_handled()
		_activate()  # sahne değişebilir: bundan sonra viewport'a dokunma
		return
	else:
		return
	get_viewport().set_input_as_handled()


func _activate() -> void:
	match sel:
		0:
			get_tree().change_scene_to_file(game_scene)
		1:
			_settings = SettingsPanel.new()
			_settings.allow_progress_reset = true
			add_child(_settings)
			_settings.closed.connect(func() -> void:
				_settings.queue_free()
				_settings = null)
		2:
			get_tree().quit()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), MenuStyle.BG)
	draw_rect(Rect2(0, 230, 480, 40), Color(0.114, 0.129, 0.161))
	# Sönük Ocak: taşlar, titreyen alevler, sıcak hale
	var glow := 0.1 + 0.03 * sin(_t * 3.0)
	draw_rect(Rect2(215, 200, 50, 30), Color(0.94, 0.63, 0.29, glow))
	draw_rect(Rect2(228, 225, 24, 5), Color(0.36, 0.35, 0.36))
	for i in 3:
		var h := roundf(9.0 + 3.0 * sin(_t * 8.0 + i * 2.1) + (4.0 if i == 1 else 0.0))
		draw_rect(Rect2(233 + i * 5, 225 - h, 4, h), Color(0.95, 0.77, 0.42) if i == 1 else Color(0.91, 0.53, 0.23))
	MenuStyle.text(self, Vector2(0, 86), "KUT", 40, MenuStyle.EMBER, 480, HORIZONTAL_ALIGNMENT_CENTER)
	MenuStyle.text(self, Vector2(0, 107), subtitle, 10, MenuStyle.MUTED, 480, HORIZONTAL_ALIGNMENT_CENTER)
	for i in ITEMS.size():
		var selected := i == sel
		MenuStyle.text(self, Vector2(0, 140 + i * 18), ("› " if selected else "") + ITEMS[i], 12, MenuStyle.EMBER if selected else MenuStyle.TEXT, 480, HORIZONTAL_ALIGNMENT_CENTER)
	MenuStyle.text(self, Vector2(0, 248), "W/S seç · Enter/E onayla", 9, MenuStyle.MUTED, 480, HORIZONTAL_ALIGNMENT_CENTER)
	if shows_progress:
		MenuStyle.text(self, Vector2(12, 262), "Koşu #%d · Kut Özü %d" % [Meta.run_count, Meta.kut_essence], 9, MenuStyle.MUTED)
	MenuStyle.text(self, Vector2(0, 262), VERSION, 9, MenuStyle.MUTED, 468, HORIZONTAL_ALIGNMENT_RIGHT)
