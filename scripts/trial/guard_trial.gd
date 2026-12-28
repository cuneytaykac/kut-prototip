class_name GuardTrial
extends Node
## Kül Bozkırı: işaretli dalganın (FightWave.guards) Körmös'lerinden birini savunan yapar (GuardRules). Tuşu yok.
## 25 Aralık: veride KAPALI (GuardRules.is_on = false); dalga savunansız, eski hâliyle gelir.
## Savunan, oyuncunun tepesine inen olmaz: yanlara inenlerden, önce oyuncunun baktığı yandaki seçilir; oyuncu onu gelirken görür.
## Tek satırla dönüş GuardRules.is_on: kapalıyken hiçbir şey yapmaz.

var is_on: bool = false                      ## Açılışta veriden (GuardRules.is_on); denetim ve ölçüm sahneye özel açıp kapatabilir, veri değişmez

var _player: Player
var _rules: GuardRules


func setup(player: Player, rules: FeelRules) -> void:
	_player = player
	_rules = rules.guard
	is_on = _rules != null and _rules.is_on


func enter(fight: RoomFight) -> void:
	if fight and _rules:
		fight.made.connect(_on_made)


## Yerleri belli, daha ağaçta değiller
func _on_made(wave: FightWave, group: Array[Enemy], striker: Enemy) -> void:
	if not is_on or wave.guards <= 0:
		return
	var aside := group.filter(func(enemy: Enemy) -> bool: return enemy is Kormos and enemy != striker)
	var ahead := aside.filter(_is_ahead)
	for enemy: Enemy in (ahead + aside.filter(func(one: Enemy) -> bool: return not _is_ahead(one))).slice(0, wave.guards):
		arm(enemy as Kormos, _rules)


func _is_ahead(enemy: Enemy) -> bool:
	return signf(enemy.position.x - _player.global_position.x) == _player.facing


## Ağaca girmeden önce: canı, kararı, görünüşü ve sesi
static func arm(kormos: Kormos, rules: GuardRules) -> void:
	kormos.arm(rules)
	kormos.add_child(GuardLook.new(kormos))
	kormos.add_child(GuardSounds.new(kormos.guard))
