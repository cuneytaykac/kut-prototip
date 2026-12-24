class_name FightTempo
extends Resource
## Dövüşün hızı: yürüyüş, kaç düşman aynı anda saldırır, isabetler ne kadar sıklaşır. Düşmanların farkındalığı da buradan verilir.

@export var title: String = ""
@export var kormos_walk_speed: float = 85.0
@export var kormos_cooldown: float = 0.2     ## Baltasını söktükten sonra yeni hamleye kadar (sn)
@export var max_attackers: int = 2           ## Aynı anda hamlede olabilen düşman
@export var hit_gap: float = 0.65            ## İki ayrı isabetin arası en az bu kadar (sn)
@export var spacing: float = 34.0            ## Aynı yandaki iki Körmös arası (birim)
@export var kormos_step: float = 32.0        ## Körmös savaştayken bu yükseklikteki basamağı çıkar ve iner; daha derine inmez (birim)
@export var extra_enemies: int = 0           ## takes_extra dalgalarına eklenen düşman
@export var blind_run: float = 60.0          ## Domuz koşuya başlarken oyuncu arkasındaysa bu kadar gidip durur (birim)

@export_group("Farkındalık")                 ## Boş olan devriye atmaz, görüş alanına gireni hep bilir
@export var kormos_awareness: AwarenessSettings
@export var archer_awareness: AwarenessSettings
@export var boar_awareness: AwarenessSettings


## Düşmanın sayıları bu tempoya göre; veri dosyası değişmez.
## Körmös diz boyundan derine inmez. Oyuncuyu koşmadan arkasında bırakan domuz odanın öbür ucuna gitmez. Gören Okçu yukarıya ve aşağıya da atar
func tuned(stats: EnemyStats) -> EnemyStats:
	var used := stats.duplicate() as EnemyStats
	if used is KormosStats:
		(used as KormosStats).walk_speed = kormos_walk_speed
		(used as KormosStats).attack_cooldown = kormos_cooldown
		(used as KormosStats).ally_spacing = spacing
		(used as KormosStats).keeps_ledge = true
		(used as KormosStats).step_height = kormos_step
		used.awareness = kormos_awareness
	elif used is BoarStats:
		(used as BoarStats).sight_range = blind_run
		used.awareness = boar_awareness
	elif used is ArcherStats:
		used.awareness = archer_awareness
		(used as ArcherStats).aims = archer_awareness != null
	return used
