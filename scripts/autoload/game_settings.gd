class_name GameSettings
extends Node
## Ayarlar (autoload: Settings) — ses, görüntü, ekran sarsıntısı ve tuş atamaları.
## Her değişiklik hemen uygulanır ve user://settings.cfg dosyasına yazılır; açılışta geri yüklenir.
## Tasarım: "Ana Menü, Duraklatma ve Ayarlar — Tasarım" tuvali.

signal changed

const PATH := "user://settings.cfg"
const BASE_SIZE := Vector2i(480, 270)
const WINDOW_SCALES: Array[int] = [2, 3, 4]
const BUSES: Array[String] = ["Master", "Music", "SFX"]

## Yeniden atanabilen eylemler (ayarlar ekranındaki sıra)
const REBINDABLE: Array[Dictionary] = [
	{"action": &"move_left", "label": "Sola git"},
	{"action": &"move_right", "label": "Sağa git"},
	{"action": &"move_down", "label": "Aşağı"},
	{"action": &"jump", "label": "Zıpla"},
	{"action": &"dash", "label": "Dash"},
	{"action": &"attack", "label": "Vuruş"},
	{"action": &"parry", "label": "Karşıla"},
	{"action": &"interact", "label": "Etkileşim"},
	{"action": &"soothe", "label": "Yatıştır"},
]

var volumes: Dictionary = {"Master": 0.8, "Music": 0.7, "SFX": 0.9}  ## 0–1
var fullscreen: bool = false
var window_scale: int = 3
var screen_shake: bool = true
var _default_keys: Dictionary = {}   ## eylem → varsayılan ana tuş (physical keycode)
var _key_overrides: Dictionary = {}  ## eylem → atanmış ana tuş


func _ready() -> void:
	_ensure_buses()
	for entry: Dictionary in REBINDABLE:
		_default_keys[entry["action"]] = primary_key(entry["action"])
	load_settings()
	apply_all()


# ---------------- Ses ----------------

func _ensure_buses() -> void:
	for bus: String in BUSES:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus)
			AudioServer.set_bus_send(idx, &"Master")


func set_volume(bus: String, value: float) -> void:
	volumes[bus] = clampf(snappedf(value, 0.1), 0.0, 1.0)
	_apply_volume(bus)
	_save_and_notify()


func _apply_volume(bus: String) -> void:
	var idx := AudioServer.get_bus_index(bus)
	if idx < 0:
		return
	var v: float = volumes[bus]
	AudioServer.set_bus_mute(idx, v <= 0.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.001)))


# ---------------- Görüntü ----------------

func set_fullscreen(value: bool) -> void:
	fullscreen = value
	_apply_display()
	_save_and_notify()


func cycle_window_scale(direction: int) -> void:
	var i := WINDOW_SCALES.find(window_scale)
	window_scale = WINDOW_SCALES[wrapi(i + direction, 0, WINDOW_SCALES.size())]
	_apply_display()
	_save_and_notify()


func set_screen_shake(value: bool) -> void:
	screen_shake = value
	_save_and_notify()


func _apply_display() -> void:
	# Oyun editörün içine gömülü çalışıyorsa pencereye dokunma: editör penceresini kaydırabiliyor.
	# Ayrı pencerede çalıştırınca (gömme kapalı) ve dışa aktarılan oyunda uygulanır.
	if Engine.is_embedded_in_editor():
		return
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var size := BASE_SIZE * window_scale
	var screen := DisplayServer.window_get_current_screen()
	var area := DisplayServer.screen_get_usable_rect(screen)
	DisplayServer.window_set_size(size)
	DisplayServer.window_set_position(area.position + (area.size - size) / 2)


# ---------------- Tuşlar ----------------

func primary_key(action: StringName) -> Key:
	for e: InputEvent in InputMap.action_get_events(action):
		var k := e as InputEventKey
		if k:
			return k.physical_keycode
	return KEY_NONE


func key_name(action: StringName) -> String:
	var code := primary_key(action)
	if code == KEY_NONE:
		return "—"
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(code))


func rebind(action: StringName, code: Key) -> void:
	_set_primary_key(action, code)
	_key_overrides[action] = code
	_save_and_notify()


func reset_keys() -> void:
	for action: StringName in _default_keys:
		_set_primary_key(action, _default_keys[action])
	_key_overrides.clear()
	_save_and_notify()


func _set_primary_key(action: StringName, code: Key) -> void:
	# Yeni tuş ana tuş olur; diğer tuşlar (ok tuşları) ve fare yedek olarak kalır
	var events := InputMap.action_get_events(action)
	InputMap.action_erase_events(action)
	var primary := InputEventKey.new()
	primary.physical_keycode = code
	InputMap.action_add_event(action, primary)
	var skipped_old_primary := false
	for e: InputEvent in events:
		var k := e as InputEventKey
		if k and not skipped_old_primary:
			skipped_old_primary = true
			continue
		if k and k.physical_keycode == code:
			continue
		InputMap.action_add_event(action, e)


# ---------------- Kayıt ----------------

func apply_all() -> void:
	for bus: String in BUSES:
		_apply_volume(bus)
	_apply_display()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	for bus: String in BUSES:
		volumes[bus] = float(cfg.get_value("audio", bus, volumes[bus]))
	fullscreen = bool(cfg.get_value("display", "fullscreen", fullscreen))
	window_scale = int(cfg.get_value("display", "window_scale", window_scale))
	if not window_scale in WINDOW_SCALES:
		window_scale = 3
	screen_shake = bool(cfg.get_value("game", "screen_shake", screen_shake))
	if cfg.has_section("input"):
		for key: String in cfg.get_section_keys("input"):
			var action := StringName(key)
			if _default_keys.has(action):
				_key_overrides[action] = int(cfg.get_value("input", key))
				_set_primary_key(action, _key_overrides[action])
		_free_parry_key()


## Yatıştır eskiden Q'daydı, Q artık Karşıla'nın: eski kayıt ikisini aynı tuşa koyarsa Yatıştır varsayılanına döner
func _free_parry_key() -> void:
	if _key_overrides.has(&"soothe") and primary_key(&"soothe") == primary_key(&"parry"):
		_key_overrides.erase(&"soothe")
		_set_primary_key(&"soothe", _default_keys[&"soothe"])


func _save_and_notify() -> void:
	var cfg := ConfigFile.new()
	for bus: String in BUSES:
		cfg.set_value("audio", bus, volumes[bus])
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.set_value("display", "window_scale", window_scale)
	cfg.set_value("game", "screen_shake", screen_shake)
	for action: StringName in _key_overrides:
		cfg.set_value("input", String(action), _key_overrides[action])
	cfg.save(PATH)
	changed.emit()
