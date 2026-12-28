class_name KormosYeniDeath
extends Node2D
## Yeni baltalının seçilen ölümü (death.png; dizilişi tools/pack_kormos_yeni.py): vuruş → göğüste kor çatlak → patlama → zırh
## dağılır → yığın; sonra yığın oyunun kül efektiyle erir. Dünyada durur. Havada ölenin klibi yere iner. Duvar dibinde ve
## kenarda yığın boş yana kayar (dağılırken); sığmayacağı dar yerde taşan yanı görünmez, onun külü aşağı düşer.
## Ağır çekim ve sesler olayları dinler (beat): ne olacağına bu düğüm karar vermez.

signal beat(name: StringName)

## Klibin saniyesi → olay. slow_from/slow_to: çatlağın sonundan dağılmanın başına (KormosYeniRoom)
const BEATS: Array = [[0.0, &"hit"], [0.33, &"slow_from"], [0.34, &"crack"], [0.62, &"slow_to"], [0.68, &"scatter"], [0.84, &"settle"]]
const SHIFT_FROM := 0.34                      ## Kayma patlamayla başlar, dağılmanın sonunda biter: parçalar o yana savrulmuş görünür
const SHIFT_TO := 0.72
const FALL := 900.0                           ## Havada ölen bu ivmeyle iner (birim/sn²)
const STEP := 2.0                             ## Zemin ve duvar yoklama adımı (birim)
const MASK_HEIGHT := 200.0
const ASH_TIME := 0.4                         ## Yığının erimesi ve külün sönmesi: toplam .55 sn
const ASH_LINGER := 0.15
const FADE_FRAMES := 10                       ## Göz klibin ilk bu kadar karesinde söner

var time: float = 0.0
var shift: float = 0.0                        ## Yığının duvar ya da boşluktan kaçtığı yol
var support := Vector2(-INF, INF)             ## Altında zemin olan, duvarsız aralık (dünya x)
var extent := Vector2.ZERO                    ## Yığının ayağa göre sol ve sağ ucu (birim)
var floor_y: float = 0.0
var body: Sprite2D
var ash: KormosYeniAsh

var _clip: TimedClip
var _at: Vector2                              ## Öldüğü yer
var _height: float = 0.0                      ## Şimdiki ayak hizası (havada öldüyse iner)
var _fall_speed: float = 0.0
var _beat: int = 0
var _side: float = 0.0
var _eye: Sprite2D                            ## Gövdeyle yürüyen göz ışığı; ilk karelerde söner
var _eye_map: EyeGlowMap
var _eye_start: float = 0.0


## at: ölenin ayağı; mirror: görünüşün yönü (+1: sayfa olduğu gibi); side: son vuruşun yönü; world: zemin ve duvar katmanları
func setup(clip: TimedClip, sheet: Texture2D, frames: Vector2i, offset: Vector2, pixel: float, at: Vector2, mirror: float, side: float,
		look: ShaderMaterial, world: int) -> void:
	_clip = clip
	_at = at
	_side = side
	_height = at.y
	top_level = true
	z_as_relative = false
	z_index = -1
	var one := Vector2(sheet.get_width() / frames.x, sheet.get_height() / frames.y)
	extent = Vector2(offset.x, offset.x + one.x) * pixel * mirror
	if extent.x > extent.y:
		extent = Vector2(extent.y, extent.x)
	var mask := Node2D.new()
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	add_child(mask)
	body = Sprite2D.new()
	body.texture = sheet
	body.hframes = frames.x
	body.vframes = frames.y
	body.centered = false
	body.offset = offset
	body.material = look
	body.scale = Vector2(mirror * pixel, pixel)
	mask.add_child(body)
	_look_around(world)
	mask.draw.connect(func() -> void: mask.draw_rect(Rect2(support.x, floor_y - MASK_HEIGHT, support.y - support.x, MASK_HEIGHT + 3.0), Color.WHITE))
	mask.queue_redraw()
	ash = KormosYeniAsh.new()
	ash.dissolve_time = ASH_TIME
	ash.linger_time = ASH_LINGER
	ash.support = support
	add_child(ash)
	_place()


## Ölen gözünün gücüyle gelir; klibin ilk karelerinde söner (devriyede öldürülenin zaten karanlık)
func light(map: EyeGlowMap, look: ShaderMaterial, level: float) -> void:
	_eye_map = map
	_eye_start = level
	_eye = Sprite2D.new()
	_eye.texture = map.atlas
	_eye.hframes = map.columns
	_eye.vframes = map.rows
	_eye.material = look.duplicate()
	body.add_child(_eye)
	_place()


## Gözün şu anki gücü; denetim okur
func eye_level() -> float:
	return float((_eye.material as ShaderMaterial).get_shader_parameter(&"level")) if _eye and _eye.visible else 0.0


## Klibin ve külün toplam süresi
func length() -> float:
	return _clip.length() + ASH_TIME + ASH_LINGER


func _process(delta: float) -> void:
	time += delta
	if _height < floor_y:
		_fall_speed += FALL * delta
		_height = minf(_height + _fall_speed * delta, floor_y)
	_place()
	while _beat < BEATS.size() and time + TimedClip.TOLERANCE >= BEATS[_beat][0]:
		beat.emit(BEATS[_beat][1])
		_beat += 1
	if time >= _clip.length() and not ash.is_playing():
		ash.play(body, floor_y, _side)
		beat.emit(&"ash")


func _place() -> void:
	body.frame = mini(_clip.frame_at(time), _clip.durations.size() - 1)
	var share := smoothstep(SHIFT_FROM, SHIFT_TO, time)
	body.position = Vector2(_at.x + shift * share, _height)
	if _eye == null:
		return
	var index := _eye_map.cell(&"death", body.frame)
	var level := _eye_start * maxf(1.0 - float(body.frame) / FADE_FRAMES, 0.0)
	_eye.visible = index >= 0 and level > 0.001
	if not _eye.visible:
		return
	_eye.frame = index
	_eye.position = _eye_map.places[index]
	var look := _eye.material as ShaderMaterial
	look.set_shader_parameter(&"level", level)
	look.set_shader_parameter(&"burst", 0.0)


## Zemini bulur, iki yanda zeminin bittiği ya da duvarın başladığı yeri arar, yığının kayacağı yolu hesaplar
func _look_around(world: int) -> void:
	var space := get_viewport().world_2d.direct_space_state
	var ray := PhysicsRayQueryParameters2D.create(_at + Vector2(0.0, -4.0), _at + Vector2(0.0, 400.0), world)
	var below := space.intersect_ray(ray)
	floor_y = _at.y if below.is_empty() else (below.position as Vector2).y
	var solid := func(spot: Vector2) -> bool:
		var query := PhysicsPointQueryParameters2D.new()
		query.position = spot
		query.collision_mask = world
		return not space.intersect_point(query, 1).is_empty()
	var holds := func(x: float) -> bool: return not solid.call(Vector2(x, floor_y - 4.0)) and solid.call(Vector2(x, floor_y + 4.0))
	var start := _at.x
	for i in 16:                                          # kenardan yarım sarkan ölebilir: en yakın basılı yerden başla
		if holds.call(_at.x + i):
			start = _at.x + i
			break
		if holds.call(_at.x - i):
			start = _at.x - i
			break
	var reach := extent.y - extent.x
	var left := start
	while left > _at.x - reach and holds.call(left - STEP):
		left -= STEP
	var right := start
	while right < _at.x + reach and holds.call(right + STEP):
		right += STEP
	support = Vector2(left, right)
	if right - left >= reach:
		shift = clampf(0.0, left - (_at.x + extent.x), right - (_at.x + extent.y))
	else:
		shift = (left + right) / 2.0 - (_at.x + (extent.x + extent.y) / 2.0)
