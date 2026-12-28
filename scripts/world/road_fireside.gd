class_name RoadFireside
extends Node
## Ara ocak odasına ateşin başını koyar: zincir "ara ocak odasına girildi" deyince (RunChain.room_entered) kurar, odayla silinir.
## Ateşin başı döngünün parçasıdır (Fireside, yol hâli): sönük başlar, oyuncu kılıcıyla yakar, Damga ve ustalık orada değişir.
## Burası yalnız yerini, oyuncuyu ve Damga yuvalarını verir. Ateş koşuya aittir: oda yeniden kurulunca yine sönüktür.

signal placed(fireside: Fireside)

@export var chain: RunChain
@export var fireside_scene: PackedScene
@export var damga_slots: DamgaSlots
@export var spot: Vector2 = Vector2(264.0, 240.0)   ## Ateşin yeri, odanın içinde: taşlar ve örs solunda kalır (birim)

var fireside: Fireside                       ## Açık odadaki; ara ocakta değilken null


func _ready() -> void:
	chain.room_entered.connect(_on_room_entered)


func _on_room_entered(kind: RunRoom.Kind, _room: RunRoom) -> void:
	fireside = null
	if kind != RunRoom.Kind.HEARTH:
		return
	fireside = fireside_scene.instantiate() as Fireside
	fireside.kind = Fireside.Kind.ROAD           # hazır olmadan önce: sönük başlasın
	fireside.position = spot
	(chain.trial.get_child(0) as Node2D).add_child(fireside)     # yeni oda hep en arkadaki çocuktur
	fireside.setup(chain.trial.player, damga_slots)
	placed.emit(fireside)
