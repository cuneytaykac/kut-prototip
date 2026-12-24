class_name RoomLook
extends Resource
## Bir odanın görünüşü: arka plan katları, zemin, nesneler. LdtkLevelLoader.room_looks içinde odaya verilir;
## görünüşü olmayan oda gri kutularla kurulur. Resmin nereden geldiği önemli değildir (kod, ElevenLabs).

const LEAP_NEAR := 240.0                     ## Bundan yakın iki sıçrama nesnesi komşudur (birim; ekranın yarısı)

@export var layers: Array[BackdropLayer] = []
@export var ground: GroundLook
@export var props: Array[PropLook] = []
@export var leaps: Array[LeapLook] = []      ## Sıçrama nesnesinin görünüşleri

@export var floor_ash: Texture2D             ## Basılan zeminin üstünden akan kül; boşsa yok
@export var foot_shadow: Color = Color(0, 0, 0, 0)   ## Figürlerin yere düşen gölgesi; saydamsa yok

@export_group("Güneş")
@export var sun_x: float = -1.0              ## Güneşin ekrandaki yeri, kamera odanın solundayken (birim); -1: güneş yok
@export var sun_follow: float = 0.05         ## Kayma oranı (güneş katınınki)
@export var rim: Color = Color(0, 0, 0, 0)   ## Karakterin güneşe bakan kenarı; saydamsa ışık yok


## Aynı türün resimlerinden, yerine göre hep aynısı; tür yoksa null
func prop(kind: String, x: float) -> PropLook:
	var fitting := props.filter(func(look: PropLook) -> bool: return look.kind == kind)
	return null if fitting.is_empty() else fitting[int(x / LdtkLevelLoader.GRID) % fitting.size()]


## Odadaki sıçrama nesnelerinin görünüşleri, yerine göre. planks: tahtadakiler (yalnız yay). Yan yana iki nesne aynı olmaz.
## draw(yer) aynıysa sonuç aynıdır: bir koşu boyunca değişmez. Seçeneği az olan tahta önce seçer
func cast_leaps(places: Array[Vector2], planks: Array[Vector2], draw: Callable) -> Dictionary[Vector2, LeapLook]:
	var chosen: Dictionary[Vector2, LeapLook] = {}
	var order := places.duplicate()
	order.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		var a_plank := a in planks
		return a.x < b.x if a_plank == (b in planks) else a_plank)
	for place: Vector2 in order:
		var near := chosen.keys().filter(func(other: Vector2) -> bool: return other.distance_to(place) <= LEAP_NEAR)
		near.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(place) < b.distance_to(place))
		var taken: Array[LeapLook] = []
		taken.assign(near.map(func(other: Vector2) -> LeapLook: return chosen[other]))
		var look := leap(place in planks, draw.call(place), taken)
		if look:
			chosen[place] = look
	return chosen


## Oraya uyan görünüşlerden biri: önce türü (ağaç ya da yay, paylarına göre), sonra taken'da olmayan biçimi.
## O türde kalmadıysa öteki tür; hiç kalmadıysa taken'ın sonundaki (en uzak komşununki) serbest kalır
func leap(on_plank: bool, draw: int, taken: Array[LeapLook] = []) -> LeapLook:
	var fits := leaps.filter(func(one: LeapLook) -> bool: return not on_plank or one.place == LeapLook.Place.ANY)
	var drawn := _by_share(fits, draw)
	if drawn == null:
		return null
	for count in range(taken.size(), -1, -1):
		var free := fits.filter(func(one: LeapLook) -> bool: return not one in taken.slice(0, count))
		var same_kind := free.filter(func(one: LeapLook) -> bool: return one.place == drawn.place)
		if free:
			return _by_share(same_kind if same_kind else free, hash(draw))
	return drawn


func _by_share(from: Array, draw: int) -> LeapLook:
	if from.is_empty():
		return null
	var ticket := posmod(draw, from.reduce(func(sum: int, one: LeapLook) -> int: return sum + one.share, 0))
	for one: LeapLook in from:
		ticket -= one.share
		if ticket < 0:
			return one
	return null
