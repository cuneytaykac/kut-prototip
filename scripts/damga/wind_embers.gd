class_name WindEmbers
extends EmberGrains
## Rüzgârla savrulan korlar: önce yükselir, esintiyle kayar, ağırlaşıp kavisle iner; zemine değen seker.

const AIR_DRAG := 1.3
const WEIGHT := 190.0                        ## Soğudukça aşağı çeken ivme
const GUST := 95.0
const BOUNCE := 0.45
const LONGER := 1.35                         ## Yolu görülsün diye EmberGrains'ten bu kat uzun yaşar

const STREAK := 0.02                        ## Kor, son bu kadar sürede gittiği yolu çizer (sn): kavis görünür
const BEHIND := -3                           ## Figürlerin arkası: yüzün ve göğsün önünden benek gibi geçmez
const HEAT: Array[Color] = [Color(1.0, 0.83, 0.4), Color(1.0, 0.6, 0.16), Color(1.0, 0.42, 0.08), Color(0.85, 0.24, 0.05)]   ## Koyusu yok: parlak alevin önünde kir gibi durur

static var dice: RandomNumberGenerator = RandomNumberGenerator.new()   ## Görüntünün kendi zarı: yakan gözleri belirleyen rastgelelik kaymaz

var floor_y: float = INF
var _time: float = dice.randf() * 50.0


func _ready() -> void:
	super()
	z_index = BEHIND


func emit(at: Vector2, velocity: Vector2, lifetime: float, lift: float = 60.0, size: float = 0.25) -> void:
	super(at, velocity, lifetime * LONGER, lift, size)


func _process(delta: float) -> void:
	if _grains.is_empty() or delta <= 0.0:
		return
	_time += delta
	for grain: Grain in _grains:
		grain.age += delta
		var spent := grain.age / grain.lifetime
		var gust := sin(_time * 2.3 + grain.position.y * 0.05) + 0.6 * sin(_time * 5.1 + grain.position.x * 0.04)
		grain.velocity.x += (gust * GUST + sin(grain.age * 19.0 + grain.lifetime * 90.0) * 60.0) * delta
		grain.velocity.y += (WEIGHT * spent - grain.lift * 1.5 * (1.0 - spent)) * delta
		grain.velocity *= exp(-AIR_DRAG * delta)
		var before := grain.position.y
		grain.position += grain.velocity * delta
		if before <= floor_y and grain.position.y > floor_y:
			grain.position.y = floor_y
			grain.velocity = Vector2(grain.velocity.x * 0.7, -absf(grain.velocity.y) * BOUNCE)
	_grains = _grains.filter(func(grain: Grain) -> bool: return grain.age < grain.lifetime)
	queue_redraw()


func _draw() -> void:
	for grain: Grain in _grains:
		var side := PixelGrid.fit(self, grain.size)
		var tone := mini(int(grain.age / grain.lifetime * HEAT.size()), HEAT.size() - 1)
		var back := -grain.velocity.normalized() * side
		var steps := clampi(int(grain.velocity.length() * STREAK / side), 0, 3)
		for i in range(steps, -1, -1):
			draw_rect(Rect2((grain.position + back * i).snappedf(side), Vector2(side, side)), HEAT[tone])
