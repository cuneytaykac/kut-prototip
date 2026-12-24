class_name FootShadows
extends Node2D
## Oyuncunun ve düşmanların yere düşen kısa gölgesi: figür zemine otursun. Yükseldikçe daralır, söner.

const HIGHEST := 60.0                        ## Bu kadar yukarıda gölge kalmaz (birim)
const PIXEL := 0.5
const HALF := 11.0                           ## Gölgenin yarı eni
const WIDE_HALF := 21.0                      ## Domuzunki

var player: Player                           ## Oyuncuyu dünya verir; boşsa yalnız düşmanlar
var _color: Color
var _ground: RoomGround


func setup(color: Color, ground: RoomGround) -> void:
	_color = color
	_ground = ground


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if player and player.is_visible_in_tree():
		_draw_under(player.global_position, HALF)
	for enemy: Enemy in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		if enemy.is_visible_in_tree() and not enemy.dead:
			_draw_under(enemy.global_position, WIDE_HALF if enemy is Boar else HALF)


func _draw_under(foot: Vector2, half: float) -> void:
	var floor_y := _ground.below(foot)
	var share := 1.0 - (floor_y - foot.y) / HIGHEST
	if share <= 0.0:
		return
	half *= lerpf(0.5, 1.0, share)
	for row in range(-2, 2):
		var wide := half * sqrt(1.0 - pow((row + 0.5) / 2.0, 2.0) * 0.8)
		draw_rect(Rect2(snappedf(foot.x - wide, PIXEL), floor_y + row * PIXEL, snappedf(wide * 2.0, PIXEL), PIXEL), Color(_color, _color.a * share))
