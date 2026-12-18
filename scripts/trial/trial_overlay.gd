class_name TrialOverlay
extends CanvasLayer
## Isı denemesi: köşedeki tuş yardımı (H) ve varsayılanı kapalı hata ayıklama yazısı (F1).
## Isı burada çubuk olarak GÖSTERİLMEZ; sayısı yalnız F1 yazısındadır.

const HELP := """A D yürü   Boşluk zıpla
J / sol fare vur (basılı tut: ağır, akkorken su ver)
K / Shift atıl
1 tek körmös   3 üç körmös   R baştan
H yardımı gizle   F1 sayılar"""

var _config: HeatTrialConfig
var _player: TrialPlayer
var _spawner: TrialSpawner

@onready var _help: Label = $Help
@onready var _debug: Label = $Debug


func setup(config: HeatTrialConfig, player: TrialPlayer, spawner: TrialSpawner) -> void:
	_config = config
	_player = player
	_spawner = spawner
	_debug.visible = false
	_player.hp_changed.connect(_show_help_text)
	_show_help_text(_player.hp, _config.player_max_hp)


func toggle_help() -> void:
	_help.visible = not _help.visible


func toggle_debug() -> void:
	_debug.visible = not _debug.visible


func _show_help_text(hp: int, max_hp: int) -> void:
	_help.text = "%s\nCan %d / %d" % [HELP, hp, max_hp]


func _process(_delta: float) -> void:
	if _debug.visible:
		_debug.text = _debug_text()


func _debug_text() -> String:
	var lines: PackedStringArray = []
	lines.append("oyuncu %s" % TrialPlayer.State.keys()[_player.state])
	var heat := _player.heat
	lines.append("ısı %d  %s  akkor %.1f sn" % [int(heat.value), TrialHeat.Stage.keys()[heat.stage], heat.white_left])
	for k: TrialKormos in _spawner.alive():
		lines.append("körmös %s  can %d" % [TrialKormos.State.keys()[k.state], k.hp])
	return "\n".join(lines)
