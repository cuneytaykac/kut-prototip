class_name FloorAsh
extends Node2D
## Basılan zeminin hemen üstünden akan ince kül (RoomLook.floor_ash). Esintiyle gelir, parçanın iki ucunda söner; ayağı örtmez.

const SHADER := preload("res://assets/scenery/shaders/floor_ash.gdshader")
const LEAST := 40.0                          ## Bundan dar parçada akmaz (birim)
const SCALE := 0.25


func setup(picture: Texture2D, ground: RoomGround) -> void:
	for one: RoomGround.Floor in ground.floors:
		if one.right - one.left < LEAST:
			continue
		var flow := Sprite2D.new()
		flow.texture = picture
		flow.centered = false
		flow.region_enabled = true
		flow.region_rect = Rect2(0, 0, (one.right - one.left) / SCALE, picture.get_height())
		flow.scale = Vector2.ONE * SCALE
		flow.position = Vector2(one.left, one.y + 1.0 - picture.get_height() * SCALE)
		var paint := ShaderMaterial.new()
		paint.shader = SHADER
		paint.set_shader_parameter(&"ends", Vector2(one.left, one.right))
		flow.material = paint
		add_child(flow)
