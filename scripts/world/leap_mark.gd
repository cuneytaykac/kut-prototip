class_name LeapMark
extends Node2D
## Sıçrama taşının göğsündeki GEÇİCİ oyma işareti: kor rengi soluk alıp verir, oyuncu yanındayken parlar. Hiç sönmez.
## Turkuaz yalnız saldırı uyarısıdır, burada kullanılmaz.

const CELL := 0.5                            ## Birim; balbalın iki pikseli
const SHAPE: PackedStringArray = [           ## Yukarı atılan iki kol ve gövdesi
	"......#......",
	".....###.....",
	"....##.##....",
	"...##...##...",
	"..##..#..##..",
	".##..###..##.",
	"##..##.##..##",
	"...##...##...",
	"..##..#..##..",
	".##..###..##.",
	"......#......",
	"......#......",
	".....###.....",
]
const GROOVE := Color(0.09, 0.07, 0.09)
const EDGE := Color(0.93, 0.80, 0.55, 0.45)  ## Oyuğun ışık alan alt kenarı
const EMBER := Color(1.0, 0.42, 0.12)
const BRIGHT := Color(1.0, 0.86, 0.45)
const REST_HEAT := 0.55
const BREATH := 0.12
const BREATH_TIME := 1.6
const HALO := 9.0                            ## Parlarken çevresine vuran ışığın yarıçapı (birim)

@export var cool_time: float = 0.18          ## Oyuncu uzaklaşınca kora dönmesi
@export var light_time: float = 0.12         ## Yanına gelince parlaması

var heat: float = REST_HEAT                  ## REST_HEAT kor, 1 oyuncu yanında
var _near: bool = false
var _time: float = 0.0


func show_near(near: bool) -> void:
	_near = near


func _process(delta: float) -> void:
	_time += delta
	var wanted := 1.0 if _near else REST_HEAT + BREATH * sin(_time * TAU / BREATH_TIME)
	heat = move_toward(heat, wanted, delta / (light_time if wanted > heat else cool_time))
	queue_redraw()


func _draw() -> void:
	var size := Vector2(SHAPE[0].length(), SHAPE.size()) * CELL
	_draw_halo(size)
	for row in SHAPE.size():
		for column in SHAPE[row].length():
			if SHAPE[row][column] == "#":
				var at := Vector2(column, row) * CELL - size / 2.0
				draw_rect(Rect2(at + Vector2(0.0, CELL), Vector2(CELL, CELL)), EDGE)
	for row in SHAPE.size():
		for column in SHAPE[row].length():
			if SHAPE[row][column] == "#":
				draw_rect(Rect2(Vector2(column, row) * CELL - size / 2.0, Vector2(CELL, CELL)), color())


## Kor: önce kızarır, yanına gelince sarıya döner
func color() -> Color:
	if heat <= REST_HEAT:
		return GROOVE.lerp(EMBER, heat / REST_HEAT)
	return EMBER.lerp(BRIGHT, (heat - REST_HEAT) / (1.0 - REST_HEAT))


func _draw_halo(size: Vector2) -> void:
	for ring in 3:
		var reach := HALO * heat * (1.0 - ring * 0.28)
		var tall := reach * (size.y + 4.0) / (size.x + 4.0)
		var points := PackedVector2Array()
		for i in 12:
			points.append(Vector2(cos(i * TAU / 12.0) * reach, sin(i * TAU / 12.0) * tall))
		draw_colored_polygon(points, Color(EMBER, 0.13 * heat))
