class_name Fireside
extends Node2D
## Ateşin başı: evdeki ocağın, ara ocağın ve bölge ocağının ortak parçası. Menü yok; durakları (çocukları) kılıçla seçilir.
## Ev ateşi hep yanar; yoldaki sönüktür, oyuncu kılıcıyla yakar, duraklar o zaman uyanır. Işığın içi güvenlidir (is_safe).
## Damga ve ustalık her ateşte değişir. Bir savuruş yalnız tek durağa değer: kılıcın ortasına en yakın olana.
## Oyuncuyu ve Damga yuvalarını dışarıdan alır (setup); odayı, çıkışı, düşmanı bilmez.

signal lit
signal used(station: FiresideStation)        ## Bir durağa vuruldu ve durak cevap verdi

enum Kind { HOME, ROAD }                     ## Ev: hep yanar · Yol (ara ocak, bölge ocağı): sönük başlar

@export var kind: Kind = Kind.HOME
@export var rules: FiresideRules

var is_lit: bool = false
var player: Player
var slots: DamgaSlots
var _struck: Array[FiresideStation] = []
var _is_spent: bool = false                  ## Bu savuruş bir durağa değdi: bitene dek başkasına değmez


func _ready() -> void:
	is_lit = kind == Kind.HOME
	for station: FiresideStation in stations():
		station.join(self)
		station.struck.connect(_on_struck)


## Oyuncu ateşin başına geldi: yuvalar kayıttaki Damgalara uyar
func setup(p_player: Player, p_slots: DamgaSlots) -> void:
	player = p_player
	slots = p_slots
	DamgaShelf.dress(slots, rules)


func stations() -> Array[FiresideStation]:
	var list: Array[FiresideStation] = []
	for child: Node in get_children():
		if child is FiresideStation:
			list.append(child as FiresideStation)
	return list


func light() -> void:
	if is_lit:
		return
	is_lit = true
	lit.emit()


## Işığın içi: düşman buraya giremez, burada saldırmaz (odayı kuran sorar)
func is_safe(spot: Vector2) -> bool:
	return is_lit and spot.distance_to(global_position) <= rules.light_radius


func _physics_process(_delta: float) -> void:
	if player == null:
		return
	var nearest := _nearest(stations(), player.global_position.x)
	for station: FiresideStation in stations():
		station.is_near = station == nearest and absf(station.global_position.x - player.global_position.x) <= rules.near
	if _struck.is_empty():
		if player.combat.phase != PlayerCombat.Phase.ACTIVE:
			_is_spent = false
		return
	var chosen := _nearest(_struck, player.combat.hitbox.global_position.x)
	_struck.clear()
	if _is_spent:
		return
	_is_spent = true
	if chosen.is_awake():
		chosen.strike()
		used.emit(chosen)


func _nearest(list: Array[FiresideStation], x: float) -> FiresideStation:
	var best: FiresideStation
	for station: FiresideStation in list:
		if best == null or absf(station.global_position.x - x) < absf(best.global_position.x - x):
			best = station
	return best


## Kılıç aynı savuruşta birkaç durağa değebilir; hangisi olduğuna kare sonunda karar verilir
func _on_struck(station: FiresideStation) -> void:
	if not station in _struck:
		_struck.append(station)
