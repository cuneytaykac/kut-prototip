class_name FiresideStation
extends Node2D
## Ateşin çevresindeki durak (ateşin kendisi, örs, Damga taşı): menü yok, kılıçla vurularak seçilir.
## Vuruşu kendi duymaz, Fireside en yakın durağa verir. Yaklaşınca üstünde tek satır yazı çıkar.
## Şimdilik kutu; resmi sonra gelir. Kullanılabilen yanar, kullanılamayan sönüktür.

signal struck(station: FiresideStation)

const HURT_LAYER := 4                        ## Oyuncunun kılıcının aradığı katman (Hurtbox)
const INK := Color(0.13, 0.11, 0.12)
const PAPER := Color(1.0, 0.95, 0.86)
const DULL := 0.45                           ## Uyuyan durağın rengi bu kadar koyulur
const FONT_SIZE := 8
const LINE_HEIGHT := 54.0                    ## Yazı yerden bu kadar yukarıda: oyuncunun başının üstünde
const LINE_Z := 20                           ## Yazı oyuncunun ve öteki durakların önünde çizilir
const LINE_WIDTH := 320.0

@export var size: Vector2 = Vector2(16.0, 22.0)   ## Kutunun eni ve boyu; ayağı düğümün yerinde

var site: Fireside
var is_near: bool = false
var _flash: float = 0.0
var _flash_color: Color = Color.WHITE
var _age: float = 0.0
var _line := Node2D.new()


## Ateşin başına katılır: kılıcın değeceği alan kurulur. Alan kutudan geniştir: vuruş oyuncuyu ileri taşır,
## üç vuruşun üçü de değsin (FiresideRules.reach_pad)
func join(p_site: Fireside) -> void:
	site = p_site
	var hurtbox := Hurtbox.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = HURT_LAYER
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	hurtbox.position = Vector2(0.0, -size.y * 0.5)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var box := RectangleShape2D.new()
	box.size = size + Vector2(site.rules.reach_pad * 2.0, 0.0)
	shape.shape = box
	hurtbox.add_child(shape)
	add_child(hurtbox)
	hurtbox.hit_received.connect(func(_hit: HitData) -> void: struck.emit(self))
	_line.z_index = LINE_Z
	_line.draw.connect(_draw_line)
	add_child(_line)


func _process(delta: float) -> void:
	_age += delta
	_flash = maxf(_flash - delta, 0.0)
	queue_redraw()
	_line.queue_redraw()


## Ateş yanmıyorsa duraklar uyur: vuruş saymaz
func is_awake() -> bool:
	return site != null and site.is_lit


## Kılıç değdi (Fireside en yakın durağı seçti)
func strike() -> void:
	pass


## Yaklaşınca çıkan tek satır
func line() -> String:
	return ""


## Kutunun rengi
func tint() -> Color:
	return Color(0.5, 0.48, 0.5)


## Vuruşun cevabı: parlak (oldu) ya da boğuk (olmadı)
func flash(bright: bool) -> void:
	_flash = site.rules.flash_time
	_flash_color = PAPER if bright else INK


func box() -> Rect2:
	return Rect2(Vector2(-size.x * 0.5, -size.y), size)


func _draw() -> void:
	var color := tint() if is_awake() else tint().darkened(DULL)
	draw_rect(box().grow(1.0), INK)
	draw_rect(box(), color)
	_draw_detail()
	if _flash > 0.0:
		draw_rect(box(), Color(_flash_color, 0.8 * _flash / site.rules.flash_time))


func _draw_line() -> void:
	var text := line()
	if not is_near or text.is_empty():
		return
	var font := ThemeDB.fallback_font
	var at := Vector2(-LINE_WIDTH * 0.5, -LINE_HEIGHT)
	_line.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, LINE_WIDTH, FONT_SIZE, 3, INK)
	_line.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, LINE_WIDTH, FONT_SIZE, PAPER)


## Kutunun üstüne durağın kendi işareti
func _draw_detail() -> void:
	pass
