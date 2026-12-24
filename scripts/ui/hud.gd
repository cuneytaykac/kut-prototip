class_name Hud
extends Control
## Gösterge: sol üstte can kareleri, Kut Kıvılcımı sayısı ve Kara İz çubuğu
## (soluk mor = Dengeli, mor = Ağır, koyu kızıl-mor ve nabızlı = Yoğun); sağ üstte Kut Özü;
## sol altta takılı Totem'ler (rezonanstaki komşular arası çizgi). Bütün veriler Events'ten gelir.

const HP_COLOR := Color(0.86, 0.55, 0.24)
const HP_EMPTY := Color(0.25, 0.22, 0.25)
const SPARK_COLOR := Color(1.0, 0.8, 0.3)
const ESSENCE_COLOR := Color(0.75, 0.9, 1.0)
const CORRUPTION_BG := Color(0.12, 0.1, 0.14)
const CORRUPTION_COLORS: Array[Color] = [Color(0.55, 0.45, 0.65), Color(0.55, 0.25, 0.75), Color(0.6, 0.12, 0.45)]
const EMPTY_SLOT := Color(0.2, 0.18, 0.22)

@export var shows_corruption: bool = true    ## Kara İz çubuğu; bozkır denemesinde yok (gösterge 18 Aralık'ta kalktı)
@export var shows_essence: bool = true       ## Kut Özü; eski bölümün parası, Kül Bozkırı'nda yok

var hp: int = 5
var max_hp: int = 5
var sparks: int = 0
var corruption: int = 0
var corruption_tier: int = 0
var kut_essence: int = 0
var _pulse: float = 0.0
var _t: float = 0.0


func _ready() -> void:
	kut_essence = Meta.kut_essence
	Events.player_health_changed.connect(_on_health_changed)
	Events.kut_sparks_changed.connect(_on_sparks_changed)
	Events.corruption_changed.connect(_on_corruption_changed)
	Events.kut_essence_changed.connect(func(amount: int) -> void:
		kut_essence = amount
		queue_redraw())
	Events.totems_changed.connect(queue_redraw)


func _process(delta: float) -> void:
	_t += delta
	if _pulse > 0.0:
		_pulse = maxf(_pulse - delta * 4.0, 0.0)
		queue_redraw()
	if corruption_tier == 2:
		queue_redraw()  # yoğunken nabız


func _on_health_changed(new_hp: int, new_max: int) -> void:
	hp = new_hp
	max_hp = new_max
	queue_redraw()


func _on_sparks_changed(amount: int) -> void:
	if amount > sparks:
		_pulse = 1.0  # toplayınca simge kısa süre büyür
	sparks = amount
	queue_redraw()


func _on_corruption_changed(value: int, tier: int) -> void:
	corruption = value
	corruption_tier = tier
	queue_redraw()


func _draw() -> void:
	for i in max_hp:
		draw_rect(Rect2(8 + i * 10, 8, 7, 7), HP_COLOR if i < hp else HP_EMPTY)
	var grow := roundf(_pulse * 2.0)
	draw_rect(Rect2(9 - grow, 21 - grow, 5 + grow * 2, 5 + grow * 2), SPARK_COLOR)
	draw_string(ThemeDB.fallback_font, Vector2(18, 28), str(sparks), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, SPARK_COLOR)
	# Kut Özü (kalıcı) — sadece sahipsen, sağ üstte
	if shows_essence and kut_essence > 0:
		draw_rect(Rect2(452, 9, 5, 5), ESSENCE_COLOR)
		draw_string(ThemeDB.fallback_font, Vector2(461, 16), str(kut_essence), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, ESSENCE_COLOR)
	if shows_corruption:
		_draw_corruption()
	_draw_totems()


func _draw_corruption() -> void:
	draw_rect(Rect2(8, 34, 42, 4), CORRUPTION_BG)
	var c: Color = CORRUPTION_COLORS[corruption_tier]
	if corruption_tier == 2:
		c = c.lightened(0.25 * (0.5 + 0.5 * sin(_t * 8.0)))
	var bar := roundf(40.0 * corruption / 100.0)
	if bar > 0.0:
		draw_rect(Rect2(9, 35, bar, 2), c)
	# eşik çizgileri (40 ve 70)
	draw_rect(Rect2(9 + 16, 34, 1, 4), Color(0.3, 0.28, 0.32))
	draw_rect(Rect2(9 + 28, 34, 1, 4), Color(0.3, 0.28, 0.32))


func _draw_totems() -> void:
	var equipped := Loadout.equipped
	for i in equipped.size():
		var id: StringName = equipped[i]
		var col := EMPTY_SLOT
		if id != &"":
			col = TotemLoadout.CATALOG.get_totem(id).axis.color
		draw_rect(Rect2(8 + i * 10, 256, 7, 7), col)
		if i > 0 and id != &"" and equipped[i - 1] != &"" and Loadout.axis_of(id) == Loadout.axis_of(equipped[i - 1]):
			draw_rect(Rect2(8 + i * 10 - 3, 259, 3, 1), col)
