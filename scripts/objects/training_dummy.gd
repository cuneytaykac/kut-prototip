class_name TrainingDummy
extends Node2D
## Antrenman kuklası (Parça 3.5) — sadece vuruş hissini test etmek için.
## Vurulunca beyaz parlar, geri sarsılır ve üstünde toplam hasar yazar. 1.5 sn vurulmazsa sayaç sıfırlanır.

const BASE_COLOR := Color(0.45, 0.5, 0.62, 1)

var _total: int = 0
var _reset_timer: float = 0.0

@onready var _body: ColorRect = $Body
@onready var _label: Label = $Label
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	_hurtbox.hit_received.connect(_on_hit)


func _process(delta: float) -> void:
	if _total > 0:
		_reset_timer -= delta
		if _reset_timer <= 0.0:
			_total = 0
			_label.text = ""


func _on_hit(hit: HitData) -> void:
	_total += hit.damage
	_reset_timer = 1.5
	_label.text = str(_total)
	_body.color = Color.WHITE
	_body.position.x = -8.0 + hit.direction * clampf(hit.knockback / 40.0, 1.0, 6.0)
	var tw := create_tween()
	tw.tween_property(_body, "color", BASE_COLOR, 0.12)
	tw.parallel().tween_property(_body, "position:x", -8.0, 0.15)
