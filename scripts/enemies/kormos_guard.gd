class_name KormosGuard
extends RefCounted
## Savunan Körmös'ün kararı (deneme, GuardRules): ne zaman duruş alır, hangi vuruşu geri çevirir, demiri ne kırar.
## Körmös yalnız sorar; görünüşü GuardLook, sesi GuardSounds dinler. Demir bitince hiçbir şeye karışmaz.

signal stance_changed(up: bool)              ## Duruşa geçti ya da duruş bitti
signal bounced(hit: HitData)                 ## Önden gelen vuruşu geri çevirdi
signal iron_broke(direction: float)          ## Omuz demiri kırıldı; direction: parçaların gideceği yan

var rules: GuardRules
var irons: int = 0
var stance_left: float = 0.0                 ## Duruşun kalanı, kurulması dahil
var is_countering: bool = false              ## Sıradaki baltası sekmenin karşılığı: parry onu karşılarsa demir kırılır
var bounces: int = 0                         ## Geri çevirdiği vuruş (ölçü)
var _kormos: Kormos
var _spent: bool = false                     ## Duruş aldı; baltasını indirmeden bir daha almaz
var _since_blow: float = INF


func _init(kormos: Kormos, guard_rules: GuardRules) -> void:
	_kormos = kormos
	rules = guard_rules
	irons = guard_rules.irons


func has_iron() -> bool:
	return irons > 0


## Duruşta, kurulurken de: yürümez, dönmez, balta kaldırmaz
func in_stance() -> bool:
	return stance_left > 0.0


## Duruşu kuruldu: önden gelen vuruşu geri çevirir
func is_guarding() -> bool:
	return stance_left > 0.0 and stance_left <= rules.stance_time


## Her fizik karesinde, Körmös boştayken (duruyor ya da yürüyor). true: bu kare duruşta ya da komboyu yiyor, yürümez ve balta kaldırmaz
func holds(delta: float) -> bool:
	_since_blow += delta
	if stance_left > 0.0:
		stance_left -= delta
		if stance_left <= 0.0:
			_end_stance()
		return true
	if not has_iron() or _spent:
		return false
	if _since_blow < rules.quiet_time:
		return true                              # komboyu yiyor: cevabını duruşa saklar
	if _wants_stance():
		_take_stance()
		return true
	return false


## Körmös boşta değilken (balta, sersemlik, basamak) saat yine işler
func wait(delta: float) -> void:
	_since_blow += delta


## Vuruş geldi. true: geri çevrildi, Körmös'e işlemez
func turns(hit: HitData) -> bool:
	if not has_iron():
		return false
	_since_blow = 0.0
	if hit.crushing:
		return false                             # ağır vuruş ve yere çakış: hep işler, demiri kırar (broken_by)
	var from_front := _kormos.facing * hit.direction < 0.0
	if is_guarding() and from_front:
		_drop_stance()
		is_countering = true
		bounces += 1
		hit.turned = rules
		bounced.emit(hit)
		return true
	_drop_stance()                               # kurulurken ya da arkadan: duruş bozulur, demir kalır
	return false


## Ağır vuruş ya da yere çakış işledi: demiri kırar. true: kırıldı, Körmös uzun süre açık kalır
func broken_by(hit: HitData) -> bool:
	if not has_iron() or not hit.crushing:
		return false
	_break(hit.direction)
	return true


## Kombonun sersemleten vuruşunu önden yedi: sersemlemez, duruşunu kurar. free: baltası kalkık, saplı ya da sökülürken değil
func braces(hit: HitData, free: bool) -> bool:
	if not has_iron() or _spent or not free or _kormos.facing * hit.direction >= 0.0:
		return false
	_take_stance()
	return true


## Baltası parry ile karşılandı. true: sekmenin karşılığıydı, demir kırıldı
func parried(direction: float) -> bool:
	_drop_stance()
	if not has_iron() or not is_countering:
		return false
	_break(direction)
	return true


## Baltası indi: yeniden duruş alabilir
func swung() -> void:
	_spent = false
	is_countering = false


## Sarsıldı, itildi: duruş bozulur
func shaken() -> void:
	_drop_stance()


func _wants_stance() -> bool:
	if not _kormos.is_on_floor() or not _kormos.is_alert() or _kormos.is_rushing() or _kormos.is_knocked():
		return false
	var player := _kormos.target()
	if player == null or player.state == Player.State.DEAD:
		return false
	var gap := player.global_position - _kormos.global_position
	return absf(gap.x) < rules.near and absf(gap.y) < rules.level


func _take_stance() -> void:
	var player := _kormos.target()
	if player:
		_kormos.turn_to(signf(player.global_position.x - _kormos.global_position.x))
	_spent = true
	stance_left = rules.form_time + rules.stance_time
	stance_changed.emit(true)


func _drop_stance() -> void:
	if stance_left > 0.0:
		stance_left = 0.0
		stance_changed.emit(false)


## Süresi doldu, vuruş gelmedi: beklemeden yeni hamle
func _end_stance() -> void:
	stance_left = 0.0
	stance_changed.emit(false)
	_kormos.hurry()


func _break(direction: float) -> void:
	irons -= 1
	_drop_stance()
	is_countering = false
	iron_broke.emit(direction)
