extends RefCounted
## Başsız kipte ekran çizilmez: oyuncunun o an gösterdiği kare ve efekt piksellerini Image üstüne boyar.
## Denetim betikleri kullanır; oyunun parçası değildir.

const SOURCE_PER_UNIT := 8     ## Karakter karelerinde bir dünya birimi kaç piksel
const CANVAS := 900


## origin: oyuncunun ayağının görüntüdeki yeri; zoom: bir dünya birimi kaç görüntü pikseli
static func paint(image: Image, player: Player, origin: Vector2, zoom: int) -> void:
	for ghost: CanvasGroup in player.get_parent().find_children("*", "CanvasGroup", false, false):
		_paint_ghost(image, ghost, origin + (ghost.global_position - player.global_position) * zoom, zoom)
	var offset := origin - player.global_position * zoom
	_paint_rects(image, (player.get_node("SpeedLines") as SpeedLines).pixels(), offset, zoom)
	_paint_rects(image, (player.get_node("DiveLines") as SpeedLines).pixels(), offset, zoom)
	if player.visible:
		_paint_body(image, player, origin + player.visual.position * zoom, zoom)
	var effects := player.get_node("Effects") as PlayerEffects
	_paint_rects(image, effects.dust.pixels(), offset, zoom)
	var trail := effects.trail.pixels()
	for cell: Vector2i in trail:
		var x := cell.x if effects.trail.scale.x > 0.0 else -cell.x - 1
		blend(image, Rect2(origin + Vector2(x, cell.y) * zoom, Vector2(zoom, zoom)), trail[cell])


static func blend(image: Image, rect: Rect2, color: Color) -> void:
	var from := rect.position.round()
	var size := Vector2i((rect.end.round() - from))
	if size.x <= 0 or size.y <= 0:
		return
	var stamp := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	stamp.fill(color)
	image.blend_rect(stamp, Rect2i(Vector2i.ZERO, size), Vector2i(from))


static func cell_image(sheet: CharacterLayerSheet, region: Rect2) -> Image:
	return _load(sheet.texture).get_region(Rect2i(region))


## Karakterin katmanları birleşmiş hâli, tam boyda; ayak noktası görüntünün ortasında
static func body_image(player: Player) -> Image:
	var body := Image.create_empty(CANVAS, CANVAS, false, Image.FORMAT_RGBA8)
	var visual := player.visual
	for layer: String in visual.clip.draw_order(visual.frame):
		var sheet := visual.layer_skin(layer).sheet_for(visual.clip.clip_name)
		if sheet:
			var cell := cell_image(sheet, sheet.region(visual.clip.cell_of(visual.frame)))
			body.blend_rect(cell, Rect2i(Vector2i.ZERO, cell.get_size()), sheet.cell.position + body.get_size() / 2)
	return body


static func _paint_body(image: Image, player: Player, origin: Vector2, zoom: int) -> void:
	var body := body_image(player)
	var material := (player.visual.get_node("Body") as Sprite2D).material as ShaderMaterial
	var overlay_amount: float = _param(material, &"overlay_amount", 0.0)
	var tint: Color = _param(material, &"tint", Color.WHITE)
	if overlay_amount > 0.0 or tint != Color.WHITE:
		var overlay: Color = _param(material, &"overlay", Color.WHITE)
		var used := body.get_used_rect()
		for y in range(used.position.y, used.end.y):
			for x in range(used.position.x, used.end.x):
				var pixel := body.get_pixel(x, y)
				if pixel.a > 0.0:
					body.set_pixel(x, y, Color((pixel * tint).lerp(overlay, overlay_amount), pixel.a))
	_place(image, body, origin, player.facing, zoom)


static func _param(material: ShaderMaterial, name: StringName, fallback: Variant) -> Variant:
	var value: Variant = material.get_shader_parameter(name)
	return fallback if value == null else value


static func _paint_ghost(image: Image, ghost: CanvasGroup, origin: Vector2, zoom: int) -> void:
	var body := Image.create_empty(CANVAS, CANVAS, false, Image.FORMAT_RGBA8)
	for sprite: Sprite2D in ghost.get_children():
		if sprite.visible:
			body.blend_rect(_load(sprite.texture), Rect2i(sprite.region_rect), Vector2i(sprite.position) + body.get_size() / 2)
	for y in body.get_height():
		for x in body.get_width():
			if body.get_pixel(x, y).a > 0.0:
				body.set_pixel(x, y, Color(1.0, 0.7, 0.35, ghost.self_modulate.a))
	_place(image, body, origin, signf(ghost.scale.x), zoom)


static func _place(image: Image, body: Image, origin: Vector2, facing: float, zoom: int) -> void:
	if facing < 0.0:
		body.flip_x()
	if zoom != SOURCE_PER_UNIT:
		@warning_ignore("integer_division")
		var size := CANVAS * zoom / SOURCE_PER_UNIT
		body.resize(size, size, Image.INTERPOLATE_BILINEAR)
	image.blend_rect(body, Rect2i(Vector2i.ZERO, body.get_size()), Vector2i(origin.round()) - body.get_size() / 2)


static func _paint_rects(image: Image, rects: Dictionary[Rect2, Color], offset: Vector2, zoom: int) -> void:
	for rect: Rect2 in rects:
		blend(image, Rect2(offset + rect.position * zoom, rect.size * zoom), rects[rect])


static func _load(texture: Texture2D) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(texture.resource_path))
	image.convert(Image.FORMAT_RGBA8)
	return image
