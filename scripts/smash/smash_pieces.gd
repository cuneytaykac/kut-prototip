class_name SmashPieces
extends Node2D
## Uçuşan kırık parçalar: savrulur, seker, yatar, sonunda ufalanır; düşmanınki küle döner. Yalnız görüntü.
## İlk anda karakterlerin önünde, sonra arkalarında çizilir. Oyunun saatiyle yürür: duraklamada havada asılı kalır.

signal touched_down(piece: Piece)            ## Sesi olan parça yere ilk kez değdi

const TURNS := 16.0                          ## Dönüş bu kadar basamaklı: piksel figür gibi
const REST_SPEED := 45.0
const CRUMBLE := 0.32                        ## Ömrün sonunda ufalanma (sn)
const FRONT_Z := 1

var settings: SmashSettings
var ground: RoomGround
var clock: float = 0.0                       ## Parçaların saati (sn)
var _pieces: Array[Piece] = []
var _front: Node2D


class Piece:
	var cut: ShardCutter.Cut
	var position: Vector2
	var velocity: Vector2
	var angle: float = 0.0
	var spin: float = 0.0
	var scale: Vector2                       ## Bir resim pikseli kaç birim; x eksi: aynalı
	var age: float = 0.0
	var lifetime: float
	var weight: float = 1.0                  ## Bez hafiftir
	var is_ash: bool = false
	var cap_bone: float = 0.0                ## Börkün kemik rengi (0-1): sahibinin malzemesindeki
	var flash: float = 0.0                   ## Bu kadar süre beyaza yakın (sn)
	var resting: bool = false
	var sound: StringName                    ## Yere ilk değdiğinde çalar; boşsa sessiz

	## Birim kare
	func area() -> float:
		return cut.area * absf(scale.x * scale.y)


func _ready() -> void:
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = preload("res://assets/effects/shard.gdshader")
	(material as ShaderMaterial).set_shader_parameter(&"cap_bone", 1.0)
	_front = Node2D.new()
	_front.z_as_relative = false
	_front.z_index = FRONT_Z
	_front.material = material
	_front.draw.connect(func() -> void: _draw_on(_front, true))
	add_child(_front)


func shown() -> int:
	return _pieces.size()


func pieces() -> Array[Piece]:
	return _pieces


## Yer kalmadıysa önce yatanlar, sonra en eskiler gider
func throw(cut: ShardCutter.Cut, at: Vector2, velocity: Vector2, scale_by: Vector2) -> Piece:
	if _pieces.size() >= settings.most_pieces:
		var oldest := 0
		for i in _pieces.size():
			if _pieces[i].resting:
				oldest = i
				break
		_pieces.remove_at(oldest)
	var piece := Piece.new()
	piece.cut = cut
	piece.position = at
	piece.velocity = velocity
	piece.scale = scale_by
	piece.spin = randf_range(0.35, 1.0) * settings.spin * (1.0 if randf() < 0.5 else -1.0)
	piece.lifetime = randf_range(settings.lifetime.x, settings.lifetime.y)
	_pieces.append(piece)
	return piece


func clear() -> void:
	_pieces.clear()
	_redraw()


func _process(delta: float) -> void:
	clock += delta
	if _pieces.is_empty():
		return
	if delta > 0.0:
		for piece: Piece in _pieces:
			piece.age += delta
			if not piece.resting:
				_fly(piece, delta)
		_pieces = _pieces.filter(func(piece: Piece) -> bool: return piece.age < piece.lifetime)
	_redraw()


func _fly(piece: Piece, delta: float) -> void:
	piece.velocity.y += settings.gravity * piece.weight * delta
	piece.angle += piece.spin * delta
	var next := piece.position + piece.velocity * delta
	if ground.is_solid(Vector2(next.x, piece.position.y - 1.0)) and not ground.is_solid(piece.position + Vector2.UP):
		piece.velocity.x *= -0.35            # duvara çarptı
		next.x = piece.position.x
	piece.position.x = next.x
	var low := _half_height(piece)
	var floor_y := ground.below(Vector2(next.x, minf(piece.position.y, next.y)))
	piece.position.y = next.y
	if next.y + low < floor_y or piece.velocity.y < 0.0:
		return
	piece.position.y = floor_y - low
	if piece.sound:
		touched_down.emit(piece)
		piece.sound = &""
	if piece.velocity.y > REST_SPEED:
		piece.velocity = Vector2(piece.velocity.x * settings.drag, -piece.velocity.y * settings.bounce)
		piece.spin *= -0.5
		return
	piece.resting = true
	var tall := PI / 2.0 if piece.cut.size.y > piece.cut.size.x else 0.0
	piece.angle = roundf((piece.angle - tall) / PI) * PI + tall      # uzun yanına yatar
	piece.position.y = floor_y - _half_height(piece)


func _half_height(piece: Piece) -> float:
	var size := piece.cut.size * absf(piece.scale.y)
	return (absf(sin(piece.angle)) * size.x + absf(cos(piece.angle)) * size.y) * 0.42


func _redraw() -> void:
	queue_redraw()
	_front.queue_redraw()


func _draw() -> void:
	_draw_on(self, false)


func _draw_on(canvas: Node2D, in_front: bool) -> void:
	for piece: Piece in _pieces:
		if (piece.age < settings.front_time) != in_front:
			continue
		var left := piece.lifetime - piece.age
		var ash := clampf(piece.age / (piece.lifetime * 0.7), 0.0, 1.0) if piece.is_ash else 0.0
		var white := 0.75 if piece.age < piece.flash else 0.0
		var state := Color(ash, white, piece.cap_bone, clampf(left / CRUMBLE, 0.0, 1.0))
		var turn := roundf(piece.angle / TAU * TURNS) / TURNS * TAU
		canvas.draw_set_transform(piece.position, turn, piece.scale)
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), piece.cut.indices, piece.cut.points,
				PackedColorArray([state]), piece.cut.uvs, PackedInt32Array(), PackedFloat32Array(), piece.cut.texture.get_rid())
	canvas.draw_set_transform(Vector2.ZERO)
