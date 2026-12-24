class_name Backdrop
extends Node2D
## RoomLook'taki katları Parallax2D olarak kurar: kendi kendine sürüklenme ve yana dönme motorun işidir.
## Kaymayı kendisi verir: sarsıntı (camera.offset) kaymaya karışmaz, bütün görüntü birlikte oynar.

const GROUP := &"backdrop"
const SWAYING := &"swaying"  ## Rüzgârla eğilen gölgelendiricisi olan resimler (kat ve eşya)
const VIEW := Vector2(480, 270)
const RISE_SHARE := 0.33     ## Nefesin ne kadarı kabarma, ne kadarı inme; kalanı dinlenme
const FALL_SHARE := 0.43
const SHAKE_ROOM := 8.0      ## Dönmeyen kat sarsıntıda kenarını göstermesin: kenar pikseli bu kadar uzar (birim)
const MOST_GUSTS := 4        ## gust.gdshaderinc'teki dizi boyu
const GUST_REACH := 60.0     ## Çakılanın otu yatırdığı uzaklık (birim); ötesi kendi rüzgârında

var _pictures: Dictionary[String, Sprite2D] = {}
var _planes: Array[Parallax2D] = []
var _gusts: Array[Gust] = []
var _bent: Array[ShaderMaterial] = []
var _look: RoomLook


class Gust:
	var place: Vector2
	var power: float
	var duration: float
	var age: float = 0.0


## Görüntünün sol üst köşesi, sarsıntı sayılmadan
static func view_corner(view: Viewport) -> Vector2:
	var camera := view.get_camera_2d()
	if camera == null:
		return Vector2.ZERO
	return camera.get_screen_center_position() - view.get_visible_rect().size / 2.0 - camera.offset


func setup(look: RoomLook, room_size: Vector2) -> void:
	_look = look
	add_to_group(GROUP)
	process_priority = 100                   # kameradan sonra
	for layer: BackdropLayer in look.layers:
		_planes.append(_build(layer, room_size))
		add_child(_planes[-1])
	_align.call_deferred()                   # oda yeni kuruldu: kamera yerine geçince, ilk kare çizilmeden


## Sarsıntı bundan sonra gelir; katlar dünyada yerinde kaldığı için zeminle aynı miktarda oynar
func _process(delta: float) -> void:
	_align()
	if not _gusts.is_empty():
		for gust: Gust in _gusts:
			gust.age += delta / gust.duration
		_gusts = _gusts.filter(func(gust: Gust) -> bool: return gust.age < 1.0)
		_send_gusts()


func _align() -> void:
	var corner := view_corner(get_viewport())
	for plane: Parallax2D in _planes:
		plane.screen_offset = corner
	_tell_sun(corner.x)


## Al bez ve karakterin kenarı güneşin yanını bilir. Her kare: silinen eski oda söndürür
func _tell_sun(corner_x: float) -> void:
	RenderingServer.global_shader_parameter_set(&"sun_rim", _look.rim if _look.sun_x >= 0.0 else Color.TRANSPARENT)
	RenderingServer.global_shader_parameter_set(&"sun_place", corner_x * (1.0 - _look.sun_follow) + _look.sun_x)


## Malzemeler paylaşılır: yarım kalan dalga sonraki odaya taşınmasın
func _exit_tree() -> void:
	_gusts.clear()
	_send_gusts()
	RenderingServer.global_shader_parameter_set(&"sun_rim", Color.TRANSPARENT)


## Kat bir an tam parlar, söner: nefesine karışmaz
func flash(layer_name: String, duration: float) -> void:
	var picture := _pictures.get(layer_name) as Sprite2D
	if picture == null:
		return
	var lit := Sprite2D.new()
	lit.texture = picture.texture
	lit.centered = false
	lit.scale = picture.scale
	lit.texture_filter = picture.texture_filter
	var glow := CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lit.material = glow
	picture.get_parent().add_child(lit)
	lit.modulate.a = 0.0
	var tween := lit.create_tween()
	tween.tween_property(lit, ^"modulate:a", 1.0, duration * 0.2)
	tween.tween_property(lit, ^"modulate:a", 0.0, duration * 0.8)
	tween.tween_callback(lit.queue_free)


## Çevredeki ot dışarı doğru yatar: dalga yerinden kenara yayılır, uzakta azalır, kendi rüzgârına yumuşak döner
func bend_grass(place: Vector2, power: float, duration: float) -> void:
	var gust := Gust.new()
	gust.place = place
	gust.power = power
	gust.duration = duration
	_gusts.append(gust)
	if _gusts.size() > MOST_GUSTS:
		_gusts.pop_front()
	_bent.clear()
	for node: CanvasItem in get_tree().get_nodes_in_group(SWAYING):
		var shaded := node.material as ShaderMaterial
		if shaded and not shaded in _bent:
			_bent.append(shaded)


func _send_gusts() -> void:
	var packed := PackedVector4Array()
	for gust: Gust in _gusts:
		packed.append(Vector4(gust.place.x, gust.place.y, gust.age, gust.power))
	packed.resize(MOST_GUSTS)
	for shaded: ShaderMaterial in _bent:
		shaded.set_shader_parameter(&"gusts", packed)
		shaded.set_shader_parameter(&"gust_reach", GUST_REACH)


func _build(layer: BackdropLayer, room_size: Vector2) -> Parallax2D:
	var plane := Parallax2D.new()
	plane.ignore_camera_scroll = true
	var sink := layer.follow if layer.sink < 0.0 else layer.sink
	plane.scroll_scale = Vector2(layer.follow, sink)
	# Yüksek odada da kat, kamera en alttayken yerinde durur
	plane.scroll_offset = layer.spot + Vector2(0.0, (room_size.y - VIEW.y) * sink)
	plane.autoscroll = Vector2(layer.drift, 0.0)
	plane.z_index = layer.order
	if layer.repeats:
		plane.repeat_size = Vector2(layer.size().x, 0.0)
		plane.repeat_times = 2 * ceili(VIEW.x / layer.size().x) + 1
	var picture := Sprite2D.new()
	picture.texture = layer.texture
	picture.centered = false
	picture.scale = Vector2.ONE / layer.pixels_per_unit
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR    # 1440 x 810 pencerede kareli desen çıkmasın
	picture.material = layer.material
	if not layer.repeats:
		var spare := SHAKE_ROOM * layer.pixels_per_unit
		picture.region_enabled = true
		picture.region_rect = Rect2(Vector2.ZERO, layer.texture.get_size()).grow(spare)
		picture.offset = -Vector2(spare, spare)
		picture.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	if layer.material:
		picture.add_to_group(SWAYING)
	_pictures[layer.resource_name] = picture
	plane.add_child(picture)
	if layer.deepens and room_size.y > VIEW.y + layer.size().y:
		var below := picture.duplicate() as Sprite2D
		below.flip_v = true
		below.position.y = layer.size().y
		plane.add_child(below)
	if layer.breath > 0.0:
		picture.modulate.a = layer.breath_low
		var breath := picture.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		breath.tween_interval(layer.breath * (1.0 - RISE_SHARE - FALL_SHARE))
		breath.tween_property(picture, ^"modulate:a", layer.breath_high, layer.breath * RISE_SHARE)
		breath.tween_property(picture, ^"modulate:a", layer.breath_low, layer.breath * FALL_SHARE)
	return plane
