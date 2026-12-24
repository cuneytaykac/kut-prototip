class_name SmashRoom
extends Node2D
## Bir odanın denemeleri: kırıp parçalama (Watch), kayaya değen el, ayak ve kılıç (RockTouch), tepki veren ot (Grass).
## Odayla kurulur, odayla silinir.

const Z := LdtkLevelLoader.SCENERY_Z

@export var look: RoomLook

var ground: RoomGround

@onready var watch: SmashWatch = $Watch
@onready var rock_touch: RockTouch = $RockTouch
@onready var grass: GrassField = $Grass
@onready var straws: Straws = $Grass/Straws
@onready var grass_watch: GrassWatch = $GrassWatch


## Çizim sırası (hepsi SCENERY_Z): zemin, ot, çatlak, kırılan eşya, parçalar, kırıntı
func setup(player: Player, room: Node2D, loader: LdtkLevelLoader, index: int, level_index: int) -> void:
	ground = RoomGround.read(loader.levels[index])
	watch.level_index = level_index
	watch.timber.setup(loader.levels[index], look, ground)
	watch.setup(player, room, ground, look.ground)
	rock_touch.setup(player, watch, RockFace.edges_of(ground.width()), look.ground)
	watch.cracks.dark = rock_touch.lip.shade
	watch.cracks.light = rock_touch.lip.sun
	for painter: Node in room.get_children():
		if painter is GroundPainter:
			watch.cracks.hollows.setup(painter as GroundPainter, look.ground, ground, rock_touch.lip.sun)
	grass.plant(look, ground, loader.level_id(index))
	grass_watch.setup(player, grass, straws)
	grass_watch.cut_grass.connect(func() -> void: watch.sounds.play(SmashSounds.GRASS, watch.sounds.rules.grass_db))
	for thing: Node in room.get_children():
		if thing is Breakable or thing is CrackedWall:
			room.move_child(thing, -1)
			(thing as Node2D).z_index = Z
			watch.sounds.prepare(thing.get(&"sound"))
			watch.sounds.prepare(thing.get(&"piece_sound"))
	watch.pieces.reparent(room)
	watch.crumbs.reparent(room)
	watch.cracks.reparent(room)
	room.move_child(watch.cracks, get_index() + 1)
