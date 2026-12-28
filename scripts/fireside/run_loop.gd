class_name RunLoop
extends Node
## Koşuyu döngüye bağlayan kanca: SteppeTrial'ın çocuğudur, kabuktan (SteppeGame) SONRA durur. Kabuğa ve denemeye dokunmaz.
##   ölünce: koşu 1. odadan başlamaz, ev ocağının sahnesi açılır (demir, ustalık, Damgalar kayıtta kalır)
##   ustalık: ilk oda kurulmadan oyuncunun gücü eldeki seviyeye çekilir (SteppeTrial.powers içinden)
##   Damga: kabuğun baştan taktıkları yerine kayıtta takılı olanlar gelir
##   demir: ölen düşmandan düşer, sayacı göstergeye eklenir
## Kabuk bunları kendi yapmaya başlayınca bu düğüm kalkar.

@export var rules: FiresideRules
@export_file("*.tscn") var home_scene: String = "res://scenes/fireside/home_fireside.tscn"
@export var damga_slots: DamgaSlots
@export var drop_scene: PackedScene
@export var hud_layer: NodePath = ^"HUDLayer"

var drops: IronDrops
var counter: IronCounter
var _trial: SteppeTrial


func _ready() -> void:
	_trial = get_parent() as SteppeTrial
	var power := Mastery.power(rules)
	if power in _trial.powers:
		_trial.power_index = _trial.powers.find(power)   # çocuk önce hazır olur: ilk oda bu güçle kurulur
	else:
		push_warning("RunLoop: ustalığın gücü denemenin güçleri arasında yok; ustalıksız oynanır")
	_trial.ready.connect(_take_over)


## Kabuk ölümü ve Damgaları devraldıktan sonra (sinyal sırası: önce o bağlandı)
func _take_over() -> void:
	var player := _trial.player
	if player == null:
		return                                   # bölüm dosyası okunamadı
	for link: Dictionary in player.died.get_connections():
		player.died.disconnect(link["callable"] as Callable)
	player.died.connect(go_home)
	if damga_slots:
		damga_slots.player = player
		DamgaShelf.dress(damga_slots, rules)
	drops = IronDrops.new()
	add_child(drops)
	drops.setup(rules, drop_scene)
	counter = IronCounter.new()
	_trial.get_node(hud_layer).add_child(counter)
	_trial.fade.cover_then_reveal()


## Ölüm: ev ocağında uyanılır
func go_home() -> void:
	_trial.fade.cover_then_reveal()
	get_tree().change_scene_to_file.call_deferred(home_scene)
