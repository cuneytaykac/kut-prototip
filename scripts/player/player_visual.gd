class_name PlayerVisual
extends Node2D
## Oyuncunun katmanlı görseli. Her katman (kaftan, kalkan, kılıç...) ayrı bir Sprite2D'dir:
## çalışırken gizlenebilir (set_layer_visible) ve başka görselle değiştirilebilir (set_layer_skin).
## Katmanlar tam boyda Stage içinde üst üste çizilir, sonuç Body ile küçültülür; katmanlar tek tek
## küçültülse aralarında ince dikiş izleri kalırdı. Orijin, karakterin ayak tabanıdır.
## Oyun mantığı içermez: hangi hareketin oynayacağını PlayerAnimator söyler.

const SILHOUETTE_SHADER := preload("res://assets/character/player/character_silhouette.gdshader")

@export var sprites: CharacterSpriteSet
@export var pixel_scale: float = 0.125       ## Kaynak pikseli → dünya birimi (294 px karakter = 36,75 birim)

## Koşu ve basan ayağın yeri: ayak yerde durur. Boşsa eski koşu zamanla oynar, bacak eğilmez
@export var plant: FootPlant:
	set(value):
		plant = value
		if is_node_ready():
			_last_x = global_position.x
			_lean(0.0)

var clip: CharacterClip                      ## Oynayan hareket
var frame: int = 0
var _shift: float = 0.0                      ## Basan ayağın resimde öne kayması (birim)
var _last_x: float = 0.0
var _rate: float = 1.0
var _time_ms: float = 0.0
var _finished: bool = false
var _clips: Dictionary[StringName, CharacterClip] = {}
var _skins: Dictionary[StringName, CharacterLayerSkin] = {}
var _nodes: Dictionary[StringName, Sprite2D] = {}
var _hidden: Dictionary[StringName, bool] = {}
var _overlay_tween: Tween
var _heat_tween: Tween

@onready var _stage: SubViewport = $Stage
@onready var _layers: Node2D = $Stage/Layers
@onready var _body: Sprite2D = $Body
@onready var _material: ShaderMaterial = _body.material


func _ready() -> void:
	var bounds := Rect2i()
	for c: CharacterClip in sprites.clips:
		_clips[c.clip_name] = c
		bounds = bounds.merge(c.bounds)
	# Sınırı tam dünya birimine yuvarla: köşeler her pencere boyutunda ekran pikseline oturur
	var unit := roundi(1.0 / pixel_scale)
	var top_left := Vector2i((Vector2(bounds.position) / unit).floor()) * unit
	var bottom_right := Vector2i((Vector2(bounds.end) / unit).ceil()) * unit
	_stage.size = bottom_right - top_left
	_layers.position = -top_left
	_body.texture = _stage.get_texture()
	_body.offset = top_left
	_body.scale = Vector2(pixel_scale, pixel_scale)
	for skin: CharacterLayerSkin in sprites.skins:
		_skins[skin.layer] = skin
		_nodes[skin.layer] = _create_layer_node(skin.layer, _layers)
	_last_x = global_position.x
	play(sprites.clips[0].clip_name)


func _process(delta: float) -> void:
	var way := _travel()
	if _finished:
		return
	if plant and plant.covers(clip.clip_name):
		_time_ms += absf(way) / plant.way_of(clip.clip_name, frame) * clip.frame_ms[frame]
	else:
		_time_ms += delta * 1000.0 * _rate
	var shown := frame
	while _time_ms >= clip.frame_ms[frame]:
		if not clip.loop and frame == clip.frame_count() - 1:
			_finished = true  # tekrarlamayan hareket son karesinde kalır
			break
		_time_ms -= clip.frame_ms[frame]
		var next := wrapi(frame + 1, 0, clip.frame_count())
		_step(clip.clip_name, next)
		frame = next
	if frame != shown:
		_refresh()


# ---------------- Hareket ----------------

## Hareketi oynatır; zaten oynuyorsa baştan almaz, yalnız hızını günceller
func play(clip_name: StringName, rate: float = 1.0) -> void:
	_rate = rate
	if clip != null and clip.clip_name == clip_name:
		return
	_show(clip_name, 0)


## Hareketi yer hızına bağlı oynatır: basan ayak yerde kaymaz (speed: birim/sn)
func play_at_speed(clip_name: StringName, speed: float) -> void:
	play(clip_name, speed / _clips[clip_name].reference_speed)


## Hareketin tek karesinde durur (klip daha kısaysa son karesinde)
func hold(clip_name: StringName, held_frame: int) -> void:
	_rate = 0.0
	held_frame = mini(held_frame, _clips[clip_name].frame_count() - 1)
	if clip.clip_name != clip_name or frame != held_frame:
		_show(clip_name, held_frame)


## Oynayan hareket bu kareye henüz gelmediyse oraya atlar
func skip_to(target_frame: int) -> void:
	if frame < target_frame:
		_show(clip.clip_name, target_frame)


## Oyuncunun koşusu
func run_clip() -> StringName:
	return plant.clip if plant else &"run"


## Tekrarlamayan hareket sonuna kadar oynadı mı
func is_finished() -> bool:
	return _finished


func set_facing(direction: float) -> void:
	_body.scale.x = pixel_scale * signf(direction)


func _show(clip_name: StringName, new_frame: int) -> void:
	if plant and clip and clip_name == plant.clip and new_frame == 0:
		new_frame = plant.entry_of(clip.clip_name)
	_step(clip_name, new_frame)
	clip = _clips[clip_name]
	frame = new_frame
	_time_ms = 0.0
	_finished = false
	_refresh()


# ---------------- Basan ayak ----------------

## Bir önceki kareden beri baktığı yöne gidilen yol. Basan ayak geride kalır, havadaki sıradaki basışa hazırlanır
func _travel() -> float:
	if plant == null:
		return 0.0
	var way := (global_position.x - _last_x) * signf(_body.scale.x)
	_last_x = global_position.x
	if absf(way) > plant.jump:
		return 0.0                              # başka yere konuldu, yürümedi
	if way == 0.0 or not plant.covers(clip.clip_name):
		return way
	if plant.is_down(clip.clip_name, frame):
		_lean(_shift - way)
	else:
		var goal := plant.next_down(frame)
		var left := -_time_ms * clip.reference_speed / 1000.0
		for ahead in posmod(goal - frame, clip.frame_count()):
			left += plant.frame_way[posmod(frame + ahead, clip.frame_count())]
		_lean(lerpf(_shift, plant.rest_shift(goal), clampf(absf(way) / maxf(left, 0.01), 0.0, 1.0)))
	return way


## Kare değişti: aynı ayak basıyorsa dünyadaki yeri değişmez
func _step(clip_name: StringName, to: int) -> void:
	if plant == null or clip == null:
		return
	if not plant.covers(clip_name):
		_lean(0.0)
	elif plant.is_same_step(clip.clip_name, frame, clip_name, to):
		_lean(_shift + plant.x_of(clip.clip_name, frame) - plant.x_of(clip_name, to))
	elif not plant.covers(clip.clip_name):
		_lean(plant.rest_shift(to) if clip_name == plant.clip and plant.is_down(clip_name, to) else 0.0)


func _lean(shift: float) -> void:
	_shift = shift
	_material.set_shader_parameter(&"foot_shift", lean() / pixel_scale)
	if plant:
		_material.set_shader_parameter(&"foot_ground", -_body.offset.y)
		_material.set_shader_parameter(&"foot_heights", Vector2(plant.boot_height, plant.hip_height) / pixel_scale)


## Çizmenin ekranda görünen kayması
func lean() -> float:
	return clampf(_shift, -plant.most, plant.most) if plant else 0.0


## Basan ayağın dünyadaki x'i; havadaysa NAN
func foot_place() -> float:
	if plant == null or not plant.covers(clip.clip_name) or not plant.is_down(clip.clip_name, frame):
		return NAN
	return global_position.x + (plant.x_of(clip.clip_name, frame) + lean()) * signf(_body.scale.x)


# ---------------- Katmanlar ----------------

func layer_names() -> Array[StringName]:
	return _nodes.keys()


func set_layer_visible(layer: StringName, value: bool) -> void:
	_hidden[layer] = not value
	_refresh()


## Katmana başka görsel takar (aynı layer adına sahip bir CharacterLayerSkin)
func set_layer_skin(skin: CharacterLayerSkin) -> void:
	_skins[skin.layer] = skin
	_refresh()


func layer_skin(layer: StringName) -> CharacterLayerSkin:
	return _skins[layer]


## Katmanın düğümü: üstüne boya takmak için (Damga işareti). Boya değişince repaint çağrılır
func layer_node(layer: StringName) -> Sprite2D:
	return _nodes[layer]


func repaint() -> void:
	_stage.render_target_update_mode = SubViewport.UPDATE_ONCE


func _create_layer_node(layer: StringName, parent: Node) -> Sprite2D:
	var node := Sprite2D.new()
	node.name = String(layer).capitalize()
	node.centered = false
	node.region_enabled = true
	parent.add_child(node)
	return node


func _refresh() -> void:
	_pose_layers(_nodes)
	_stage.render_target_update_mode = SubViewport.UPDATE_ONCE  # yalnız kare değişince çizilir


func _pose_layers(nodes: Dictionary[StringName, Sprite2D]) -> void:
	var order := clip.draw_order(frame)
	for depth in order.size():
		var layer := StringName(order[depth])
		var node := nodes[layer]
		var sheet := _skins[layer].sheet_for(clip.clip_name)
		node.visible = sheet != null and not _hidden.get(layer, false)
		if not node.visible:
			continue
		node.z_index = depth
		node.texture = sheet.texture
		node.region_rect = sheet.region(clip.cell_of(frame))
		node.position = sheet.cell.position


# ---------------- Renk ve gölge ----------------

## Kalıcı renk çarpanı (Yoğun Kara İz)
func set_tint(color: Color) -> void:
	_material.set_shader_parameter(&"tint", color)


## Karakterin üstüne renk bindirir; amount 0 = yok, 1 = düz renk
func set_overlay(color: Color, amount: float) -> void:
	if _overlay_tween:
		_overlay_tween.kill()
	_material.set_shader_parameter(&"overlay", color)
	_set_overlay_amount(amount)


## Rengi bindirir ve back_time saniyede söndürür
func flash(color: Color, amount: float, back_time: float) -> void:
	set_overlay(color, amount)
	_overlay_tween = create_tween()
	_overlay_tween.tween_method(_set_overlay_amount, amount, 0.0, back_time)


## Tek katmanı kendi renginde kızıştırır ve back_time saniyede söndürür (Kor'un parlaması); öteki katmanlar değişmez
func heat_layer(layer: StringName, amount: float, back_time: float) -> void:
	if _heat_tween:
		_heat_tween.kill()
	_heat_tween = create_tween()
	_heat_tween.tween_method(_set_heat.bind(_nodes[layer]), amount, 0.0, back_time)


func _set_heat(amount: float, node: Sprite2D) -> void:
	node.modulate = Color(1.0 + amount, 1.0 + amount, 1.0 + amount)
	repaint()


func _set_overlay_amount(amount: float) -> void:
	_material.set_shader_parameter(&"overlay_amount", amount)


## O anki duruşun tek renkli, saydam kopyası (dash gölgesi). Ekleyip söndürmek çağıranın işi.
func create_ghost(color: Color) -> Node2D:
	var ghost := CanvasGroup.new()
	ghost.self_modulate.a = color.a
	ghost.scale = _body.scale
	var silhouette := ShaderMaterial.new()
	silhouette.shader = SILHOUETTE_SHADER
	silhouette.set_shader_parameter(&"silhouette_color", color)
	var nodes: Dictionary[StringName, Sprite2D] = {}
	for layer: StringName in _nodes:
		nodes[layer] = _create_layer_node(layer, ghost)
		nodes[layer].material = silhouette
	_pose_layers(nodes)
	for node: Sprite2D in nodes.values():
		node.z_index = 0  # tek renk: sıra önemsiz, gölge karakterin arkasında kalsın
	return ghost
