class_name FiresideStone
extends FiresideStation
## Damga taşı: her harekete bir taş. Vurdukça eldeki sıradaki Damga kılıca geçer, sonuncudan sonra hareket boş kalır. Bedava.
## Elde o hareketin Damgası yoksa taş sönüktür, vuruş boğuk kalır.

signal changed(slot: Damga.Slot, damga: Damga)

const STONE := Color(0.47, 0.44, 0.46)
const MARK := Vector2(6.0, 8.0)              ## Taştaki işaretin kutusu

@export var slot: Damga.Slot = Damga.Slot.COMBO

var _rest: float = 0.0


func _process(delta: float) -> void:
	super(delta)
	_rest = maxf(_rest - delta, 0.0)


func strike() -> void:
	if _rest > 0.0:
		return
	_rest = site.rules.stone_rest
	if DamgaShelf.found(site.rules, slot).is_empty():
		flash(false)
		return
	var damga := DamgaShelf.next(site.rules, slot)
	DamgaShelf.wear(site.rules, slot, damga)
	DamgaShelf.dress(site.slots, site.rules)
	flash(true)
	changed.emit(slot, damga)


func line() -> String:
	var move := DamgaShelf.MOVES[slot]
	var worn := DamgaShelf.worn(site.rules, slot)
	if worn:
		return "%s: %s takılı. Vur, çıkar." % [move, DamgaShelf.TRIBES[worn.tribe]]
	var found := DamgaShelf.found(site.rules, slot)
	if found.is_empty():
		return "%s. Damgası yok." % move
	return "%s: boş. Vur, %s tak." % [move, DamgaShelf.TRIBES[found[0].tribe]]


func tint() -> Color:
	return STONE


func _draw_detail() -> void:
	var found := DamgaShelf.found(site.rules, slot)
	if found.is_empty():
		return
	var worn := DamgaShelf.worn(site.rules, slot)
	var mark := Rect2(Vector2(-MARK.x * 0.5, -size.y + 4.0), MARK)
	if worn:
		var beat := 0.5 + 0.5 * sin(_age * 4.0)
		draw_rect(mark.grow(1.0 + beat), Color(worn.mark_color, 0.35))
		draw_rect(mark, worn.mark_color.lightened(0.25 * beat) if is_awake() else worn.mark_color.darkened(DULL))
	else:
		draw_rect(mark, found[0].mark_color.darkened(0.6), false, 1.0)
