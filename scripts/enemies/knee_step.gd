class_name KneeStep
extends RefCounted
## Körmös'ün diz boyu basamağını ölçer: aşağısı mı, üstüne sıçranır mı, hangi hızla. Yalnız bakar; sıçrayan Kormos'tur.

const SLACK := 2.0                           ## Ölçü payı

var _kormos: Kormos
var _data: KormosStats
var _size: Vector2                           ## Gövdesi
var _rise: float = 0.0                       ## Son bulunan basamağın yüksekliği
var _gap: float = 0.0                        ## ve gövdenin önüne uzaklığı


func _init(kormos: Kormos, data: KormosStats) -> void:
	_kormos = kormos
	_data = data
	_size = HitPath.box_of(kormos).size


## Oyuncu, inilecek kadar alçakta
func is_below(gap_y: float) -> bool:
	return _data.step_height > 0.0 and gap_y > _data.axe_low_height and gap_y <= _data.step_height + SLACK


## Yürürken kenarı geçti: ayağının altında zemin yok, gövdesinin ardı hâlâ basamakta
func is_past_edge() -> bool:
	if _data.step_height <= 0.0 or not _kormos.is_on_floor():
		return false
	var foot := _kormos.global_position
	var ray := PhysicsRayQueryParameters2D.create(foot - Vector2(0.0, SLACK), foot + Vector2(0.0, 6.0), _kormos.collision_mask)
	return _kormos.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


## Basamağın dibinden balta, bu uzaklıktaki oyuncuya yetişir: sıçramaz, dibine yürür
func reaches_from_foot(player_gap: float) -> bool:
	return player_gap - _gap <= _data.axe_trigger_range


## O yanda, step_run'dan yakında, üstü boş bir basamak var
func finds(side: float) -> bool:
	if _data.step_height <= 0.0 or not _kormos.is_on_floor():
		return false
	var here := _kormos.global_transform
	var hit := KinematicCollision2D.new()
	if not _kormos.test_move(here, Vector2(side * _data.step_run, 0.0), hit):
		return false
	_gap = absf(hit.get_travel().x)
	var foot := _kormos.global_position
	var x := foot.x + side * (_size.x / 2.0 + _gap + SLACK)
	var ray := PhysicsRayQueryParameters2D.create(Vector2(x, foot.y - _data.step_height - SLACK), Vector2(x, foot.y - SLACK), _kormos.collision_mask)
	var top := _kormos.get_world_2d().direct_space_state.intersect_ray(ray)      # yüksek duvarın içinden başlayan ışın bulamaz
	if top.is_empty():
		return false
	_rise = foot.y - (top["position"] as Vector2).y
	var up := Vector2(0.0, -_rise - _data.step_clearance)
	return not _kormos.test_move(here, up) and not _kormos.test_move(here.translated(up), Vector2(side * _way(), 0.0))


## finds'in bulduğu basamağın üstüne, kenarından step_inset içeri indiren hız
func launch(side: float) -> Vector2:
	var gravity := _data.gravity
	var speed := sqrt(2.0 * gravity * (_rise + _data.step_clearance))
	return Vector2(side * _way() / (speed / gravity + sqrt(2.0 * _data.step_clearance / gravity)), -speed)


func _way() -> float:
	return _gap + _size.x + _data.step_inset
