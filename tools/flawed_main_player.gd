class_name FlawedMainPlayer
extends FlawedPlayer
## Kusurlu oynatıcı ana oyunda: odanın bütün düşmanlarını keser. Gölgeye değmez, biraz uzağından vurur. Ölçer: measure_rooms.

const SHADE_NEAR := 27.0                     ## Gölge dokununca yakar

var game: GameWorld
var is_playing := false


func _hero() -> Player:
	return game.player


func _is_on() -> bool:
	return is_playing


func _living() -> Array[Enemy]:
	var found: Array[Enemy] = []
	for item: Variant in game._room_enemies:
		if is_instance_valid(item) and not (item as Enemy).dead:
			found.append(item as Enemy)
	return found


## Karşılanabilen hamleler
func _attackers() -> Array[Enemy]:
	return _living().filter(func(enemy: Enemy) -> bool: return (enemy is Kormos or enemy is Boar) and enemy.hit_in() < INF)


func _attack(player: Player, enemies: Array[Enemy]) -> void:
	for enemy: Enemy in enemies:
		var gap := enemy.global_position.x - player.global_position.x
		if enemy is CorruptionShade and absf(gap) < SHADE_NEAR and absf(enemy.global_position.y - player.global_position.y) < 30.0:
			_go(-signf(gap))
			return
	super(player, enemies)
