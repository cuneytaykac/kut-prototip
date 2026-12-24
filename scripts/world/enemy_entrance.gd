class_name EnemyEntrance
extends Node2D
## Bir dalganın sahaya gelişi. Düşman ayağını basana kadar sahnede yoktur: vurmaz, vurulmaz.
## Basınca stepped_in; hepsi basıp görüntü bitince kendini siler.

signal stepped_in(enemy: Enemy)
signal set_off(enemy: Enemy, time: float)    ## Gökten inmeye başladı; time: yere değmesine (sn)

@export var strikes: bool = false            ## Gelişi vurur: ilk düşman oyuncunun üstüne iner

var fight: RoomFight                         ## Kimi sarsar, ne zaman inebilir: oradan okur (RoomFight verir)
var _coming: Array[Enemy] = []
var _refit: Callable


## Düşmanların yeri verilmiştir. refit(düşman): oyuncu o sırada yürüdüyse yeri yeniden seçer
func bring(enemies: Array[Enemy], refit: Callable) -> void:
	_coming = enemies.duplicate()
	_refit = refit


func _step_in(enemy: Enemy) -> void:
	_coming.erase(enemy)
	stepped_in.emit(enemy)


## Oda yarıda kapandıysa gelmekte olanlar da silinir
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for enemy: Enemy in _coming:
			enemy.free()
