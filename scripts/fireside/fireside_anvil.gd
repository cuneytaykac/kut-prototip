class_name FiresideAnvil
extends FiresideStation
## Örs: ustalık buradan alınır. Üç vuruş; üçüncüsünde demir gider, seviye kayda yazılır. Ara verilirse sayım silinir, demir gitmez.
## Demir yetmiyorsa ya da bölge kilidi varsa vuruş boğuk kalır.

signal bought(level: int)

const IRON := Color(0.42, 0.43, 0.5)
const HOT := Color(1.0, 0.56, 0.2)
const PIP := Vector2(3.0, 3.0)               ## Vuruş sayacının karesi

@export var said: String = "Yazıyorum."      ## Erlik'in sözü (15. karar)

var count: int = 0
var _forget: float = 0.0
var _said: float = 0.0


func _process(delta: float) -> void:
	super(delta)
	_said = maxf(_said - delta, 0.0)
	if count > 0:
		_forget -= delta
		if _forget <= 0.0:
			count = 0


func strike() -> void:
	if Mastery.state(site.rules) != Mastery.State.READY:
		count = 0
		flash(false)
		return
	count += 1
	_forget = site.rules.anvil_forget
	flash(true)
	if count < site.rules.anvil_strikes:
		return
	count = 0
	if Mastery.buy(site.rules):
		_said = site.rules.note_time
		bought.emit(Meta.mastery)


func line() -> String:
	if _said > 0.0:
		return "%s Ustalık %d senin." % [said, Meta.mastery]
	var rules := site.rules
	match Mastery.state(rules):
		Mastery.State.READY:
			return "Ustalık %d. %d demir. Örse %d kez vur." % [Meta.mastery + 1, Mastery.price(rules), rules.anvil_strikes - count]
		Mastery.State.POOR:
			return "Ustalık %d. %d / %d demir." % [Meta.mastery + 1, Meta.iron, Mastery.price(rules)]
		Mastery.State.LOCKED:
			return "Ustalık %d sende. %s" % [Meta.mastery, rules.lock_line]
	return "Ustalığın tam."


func tint() -> Color:
	return IRON.lerp(HOT, 0.55) if Mastery.state(site.rules) == Mastery.State.READY else IRON


func _draw_detail() -> void:
	draw_rect(Rect2(-size.x * 0.5 - 3.0, -size.y, size.x + 6.0, 4.0), tint().lightened(0.2) if is_awake() else tint().darkened(DULL))
	for index: int in Meta.mastery:
		draw_rect(Rect2(Vector2(-size.x * 0.5 + 2.0 + index * (PIP.x + 1.0), -6.0), PIP), HOT)
	for index: int in count:
		draw_rect(Rect2(Vector2(-size.x * 0.5 + index * (PIP.x + 2.0), -size.y - 6.0), PIP), PAPER)
