class_name GroundCracks
extends Node2D
## Odada kalan kırıklar: çakışın yerde, tutunan yumruğun duvarda açtıkları. Oda bitene dek dururlar.
## Eskisinin yerine yeniden vurulunca yenisi açılmaz, oradaki bir kademe büyür. Sınır dolunca en eskisi gider, ama yalnız ekranda
## görünmezken: oyuncu bir kırığın silindiğini görmez. Görünenler sınırı aşarsa biri görüşten çıkana dek beklenir.

const MARGIN := 24.0                         ## Ekranın bu kadar dışı da görünür sayılır: kamera kayar, sarsılır
const SKIN := 1.5                            ## Kırık, kayanın yanına ve altına bundan yakın gitmez (birim)

var dark: Color                              ## Kayanın en koyu ve en açık rengi
var light: Color
var ground: RoomGround
var rules: SmashSettings
var _cracks: Array[RockCrack] = []           ## En eskisi başta; büyüyen sona geçer

@onready var hollows: RockHollows = $Hollows


## Çakışın kırığı. foot: ayağın bastığı yer; reach: iki yanın uzunluğu
func open(foot: Vector2, reach: Vector2) -> void:
	var old := _near(foot, 0.0, Vector2(rules.same_ground, 1.0))
	if old:
		_grow(old)
		return
	var crack := FloorCrack.new()
	crack.reach = reach
	crack.is_rock = func(place: Vector2) -> bool: return [Vector2(-SKIN, 0.0), Vector2(SKIN, 0.0), Vector2(0.0, SKIN * 2.0)].all(func(off: Vector2) -> bool: return ground.is_drawn(place + off))
	_keep(crack, foot)


## Tutunan yumruğun kırığı, below kadar altından. side: kaya hangi yanda. Oradaki kırık son kademesindeyse null: kaya artık kopmaz
func split(hand: Vector2, side: float, below: float, length: float) -> RockCrack:
	var old := _near(hand, side, Vector2(1.0, rules.same_wall))
	if old:
		return old if _grow(old) else null
	if not hollows.has_room():
		return null
	var crack := WallCrack.new()
	crack.side = side
	crack.below = below
	crack.length = length
	crack.face = hollows.face.bind(side)
	crack.is_rock = func(place: Vector2) -> bool: return ground.is_solid(place + Vector2(side, 0.0)) and not hollows.is_gone(place)
	_keep(crack, hand)
	return crack


## Kırığın yerinden kopan taş: oyuğu kalır, üstünden geçen çizgiler onunla gider
func dig(crack: RockCrack, stone: Array[Vector2i]) -> void:
	var gone := hollows.dig(crack, stone)
	for one: RockCrack in _on(true):
		if one.area.intersects(gone, true):
			one.lose(hollows.is_gone)


func count() -> int:
	return _cracks.size()


func on_walls() -> Array[RockCrack]:
	return _on(true)


func on_ground() -> Array[RockCrack]:
	return _on(false)


func _on(walls: bool) -> Array[RockCrack]:
	return _cracks.filter(func(crack: RockCrack) -> bool: return (crack.side != 0.0) == walls)


## Aynı yerdekilerin en yakını
func _near(spot: Vector2, side: float, reach: Vector2) -> RockCrack:
	var nearest: RockCrack = null
	for crack: RockCrack in _cracks:
		var off := (crack.spot - spot).abs()
		if crack.side == side and off.x <= reach.x and off.y <= reach.y and (nearest == null or off.length() < (nearest.spot - spot).length()):
			nearest = crack
	return nearest


func _grow(crack: RockCrack) -> bool:
	if not crack.grow():
		return false
	_cracks.erase(crack)
	_cracks.append(crack)
	return true


func _keep(crack: RockCrack, spot: Vector2) -> void:
	crack.spot = spot
	crack.dark = dark
	crack.light = light
	crack.growth = rules.wall_growth if crack.side != 0.0 else rules.ground_growth
	crack.thickness = rules.crack_thickness
	add_child(crack)
	crack.open()
	_cracks.append(crack)
	_forget()


func _ready() -> void:
	set_process(false)


func _process(_delta: float) -> void:
	_forget()


## Fazlası görüşten çıkana dek her karede yeniden bakılır
func _forget() -> void:
	var walls := _forget_oldest(_on(true), rules.most_wall_cracks)
	var floors := _forget_oldest(_on(false), rules.most_ground_cracks)
	set_process(walls or floors)


## Yalnız fazlası kadar, baştan. Görünen bekler: onun yerine daha yenisi gitmez. Bekleyen varsa true
func _forget_oldest(cracks: Array[RockCrack], most: int) -> bool:
	var waits := false
	for crack: RockCrack in cracks.slice(0, maxi(cracks.size() - most, 0)):
		if _is_seen(crack):
			waits = true
			continue
		hollows.fill(crack)
		_cracks.erase(crack)
		crack.queue_free()
	return waits


func _is_seen(crack: RockCrack) -> bool:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	return view.grow(MARGIN).intersects(crack.area)
