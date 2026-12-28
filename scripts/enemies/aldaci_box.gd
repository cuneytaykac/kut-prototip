class_name AldaciBox
extends Node2D
## Aldaçı'nın YER TUTUCU görünüşü: düz kutu gövde (annesinin Body kutusu), elinde bir çubuk, iki göz, başının üstünde can çizgisi.
## Görünüşü ve silahı daha tasarlanmadı; bu yalnız mekanik denemesi içindir. Uyarı (turkuaz): donduğu an çubuk ve gözler parlar,
## dalıştan önce kanadı kapanır ve hattı ince bir çizgiyle görünür.
## Kanat: havadayken vurulan kutusu kadar çizilir (koyu kül, ucu kor); donunca gövdeye kapanır; kırılınca bir yanı kopuk kalır.

const FLASH := 0.1

var _boss: Aldaci
var _data: AldaciStats
var _flash: float = 0.0
var _age: float = 0.0


func _ready() -> void:
	_boss = get_parent() as Aldaci
	_data = _boss.stats as AldaciStats
	(_boss.get_node(^"Body") as ColorRect).pivot_offset = Vector2(_data.body_size.x / 2.0, _data.body_size.y)   # annesi daha hazır değil


## Vuruşu karşılandı
func clash() -> void:
	_flash = FLASH


## Yere vurdu
func thud() -> void:
	_flash = FLASH


func _process(delta: float) -> void:
	_age += delta
	_flash = maxf(_flash - delta, 0.0)
	_boss.body.rotation = _lean()
	queue_redraw()


## Gövdenin yatışı: dalarken yönüne, saplıyken öne, taşların altında ve düşünce yere
func _lean() -> float:
	match _boss.state:
		Aldaci.State.DIVE:
			return _boss.dive_way.angle() - PI / 2.0
		Aldaci.State.SLIDE, Aldaci.State.STUCK:
			return _boss.facing * 0.35
		Aldaci.State.BURIED, Aldaci.State.DOWN:
			return _boss.facing * 1.35 if _boss.is_on_floor() else _boss.facing * 0.6
		Aldaci.State.SWEEP_PULL, Aldaci.State.SWEEP_HOLD:
			return -_boss.facing * 0.12
		Aldaci.State.SWEEP:
			return _boss.facing * 0.18
	return 0.0


func _draw() -> void:
	if _boss.dead:
		return
	_draw_wings()
	var warn := _boss.is_warning()
	var lit := warn and fmod(_age, 0.1) < 0.06
	var tall := _data.body_size.y
	var hand := Vector2(_boss.facing * 6.0, -tall * 0.55)
	var stick := _data.warn_color if lit or _flash > 0.0 else _data.stick_color
	var angle := _stick_angle()
	draw_line(hand - Vector2.from_angle(angle) * 8.0, hand + Vector2.from_angle(angle) * _data.stick_length, stick, 3.0)
	if _boss.state == Aldaci.State.SWEEP:
		var reach := _data.sweep_reach
		draw_rect(Rect2(Vector2(minf(0.0, _boss.facing * reach.x), -reach.y * 0.62), Vector2(reach.x, reach.y * 0.3)), Color(_data.warn_color, 0.55))
	if _boss.state == Aldaci.State.LOCK and _data.aim_line_alpha > 0.0:
		var way := _boss.dive_goal - _boss.global_position
		for i in range(1, 9):
			draw_circle(way * (i / 9.0) + Vector2(0.0, -tall * 0.3) * (1.0 - i / 9.0), 1.5, Color(_data.warn_color, _data.aim_line_alpha))
	if _boss.state not in [Aldaci.State.BURIED, Aldaci.State.DOWN, Aldaci.State.DIVE]:
		var eye := _data.warn_color if warn else _data.eye_color
		for side: float in [0.0, 1.0]:
			draw_rect(Rect2(Vector2(_boss.facing * (2.0 + side * 6.0) - 1.5, -tall + 10.0), Vector2(3, 3)), eye)
	# Can çizgisi ve yarı işareti
	var wide := 44.0
	var top := Vector2(-wide / 2.0, -tall - 12.0)
	draw_rect(Rect2(top, Vector2(wide, 3)), Color(0.08, 0.07, 0.09, 0.8))
	draw_rect(Rect2(top, Vector2(wide * clampf(float(_boss.hp) / _boss.max_hp, 0.0, 1.0), 3)), Color(0.86, 0.3, 0.24))
	for share: float in [_data.phase2_share, _data.phase3_share]:
		draw_rect(Rect2(top + Vector2(wide * share - 0.5, -1.0), Vector2(1, 5)), Color(0.95, 0.9, 0.78))
	# Kanadın gücü: havada alınan her isabet bir işaret; üçüncüde düşer, altıncıda kanat kırılır
	if _boss.phase == 2:
		for i in _data.wing_break_hits:
			var at := top + Vector2(i * 5.0 + (4.0 if i >= _data.air_hits_to_fall else 0.0), -6.0)
			draw_rect(Rect2(at, Vector2(3, 3)), _data.mark_color if i < _boss.air_hits else Color(0.08, 0.07, 0.09, 0.6))


## Kanatlar. Açıkken vurulan kutusu kadar; kapalıyken (donarken, dalarken, yerde) gövdenin yanında kısa; 3. aşamada biri kopuk
func _draw_wings() -> void:
	if _boss.phase < 2:
		return
	var tall := _data.body_size.y
	var half := _data.body_size.x / 2.0
	if _boss.has_open_wing():
		var high := _data.wing_above + _data.wing_below
		var flap := sin(_age * 5.0) * 2.0
		for side: float in [-1.0, 1.0]:
			var root := Vector2(side * half, -_data.wing_above)
			var tip := Vector2(side * _data.wing_reach, -_data.wing_above + flap)
			draw_colored_polygon(PackedVector2Array([root, tip, tip + Vector2(0.0, high * 0.45), Vector2(side * _data.wing_reach * 0.55, _data.wing_below), root + Vector2(0.0, high)]), _data.wing_color)
			for i in 5:
				var along := lerpf(half + 12.0, _data.wing_reach - 3.0, i / 4.0)
				var low := lerpf(_data.wing_below, -_data.wing_above + high * 0.45, clampf((along / _data.wing_reach - 0.55) / 0.45, 0.0, 1.0))
				draw_rect(Rect2(Vector2(side * along - 1.5, low - 3.0), Vector2(3, 3)), _data.wing_tip_color)
		return
	if _boss.state in [Aldaci.State.BURIED, Aldaci.State.DOWN, Aldaci.State.DIVE]:
		return                               # gövde yatık: kapalı kanat gövdeyle birlikte sayılır
	for side: float in [-1.0, 1.0]:
		var broken := _boss.phase == 3 and side == -_boss.facing   # kırık kanat arkada: kısa, sivri bir kök
		var long := tall * (0.28 if broken else 0.8)
		draw_rect(Rect2(Vector2(side * half - (4.0 if side < 0.0 else 0.0), -tall * 0.85), Vector2(4.0, long)), _data.wing_color)
		if broken:
			draw_rect(Rect2(Vector2(side * (half + 1.0) - 1.5, -tall * 0.85 + long), Vector2(3, 3)), _data.wing_tip_color)


func _stick_angle() -> float:
	var side := _boss.facing
	match _boss.state:
		Aldaci.State.SWEEP_PULL, Aldaci.State.SWEEP_HOLD:
			return PI / 2.0 + side * 2.3         # arkaya, yukarı
		Aldaci.State.SWEEP:
			return PI / 2.0 - side * 1.45        # öne, yatay
		Aldaci.State.OPEN, Aldaci.State.STAGGER:
			return PI / 2.0 - side * 0.5
		Aldaci.State.AIM, Aldaci.State.LOCK:
			return (_boss.dive_goal - _boss.global_position).angle() if _boss.state == Aldaci.State.LOCK else PI / 2.0 - side * 0.8
		Aldaci.State.DIVE:
			return _boss.dive_way.angle()
		Aldaci.State.SLIDE, Aldaci.State.STUCK:
			return PI / 2.0 - side * 0.25        # yere saplı
		Aldaci.State.BURIED, Aldaci.State.DOWN:
			return PI / 2.0 - side * 1.5
	return PI / 2.0 - side * 0.2
