class_name GuardSwitch
extends Label
## KULLANILMIYOR (24 Aralık: savunan Körmös kalıcı oldu, 0 tuşu kalktı; hiçbir sahne bu düğümü kurmaz).
## Eskiden: Kül Bozkırı denemesi, 0 tuşu: savunan Körmös'ü açıp kapatır (GuardTrial); sol altta, tempo yazısının üstünde yazar.
## TrialSwitch'in çocuğudur: menüden açılan oyunda onunla birlikte silinir. Karar çıkınca bu dosya ve TrialSwitch'teki satırı kalkar.

const KEY := KEY_0
const RISE := 11.0                           ## Tempo yazısının bu kadar üstünde (piksel)

var _guards: GuardTrial


func _init(guards: GuardTrial) -> void:
	name = &"GuardSwitch"
	_guards = guards


func _ready() -> void:
	var below := get_parent() as Label
	position = Vector2(0.0, -RISE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_font_size_override(&"font_size", below.get_theme_font_size(&"font_size"))
	add_theme_color_override(&"font_outline_color", below.get_theme_color(&"font_outline_color"))
	add_theme_constant_override(&"outline_size", below.get_theme_constant(&"outline_size"))
	_write()


func _write() -> void:
	text = "Savunan Körmös: %s  [0]" % ("açık" if _guards.is_on else "kapalı")


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY:
		_guards.is_on = not _guards.is_on
		_write()
