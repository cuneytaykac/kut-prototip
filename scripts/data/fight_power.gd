class_name FightPower
extends Resource
## Oyuncunun gücü ile düşmanların canı: kim kaç vuruşta ölür (Kül Bozkırı denemesi, F7 / Y).
## Hasar burada on katıyla sayılır: yüzde 41'lik bir güçlenme ancak böyle vuruş sayısına yansır.

const SCALE := 10.0

@export var title: String = ""
@export var strength: float = 1.0            ## Oyuncunun her hasarının çarpanı (Ustalık)
@export var kormos_hp: int = 42
@export var kormos_yeni_hp: int = 0         ## Yeni baltalı (KormosYeni), savunması olduğu için ayrı; 0: kormos_hp
@export var archer_hp: int = 20
@export var boar_hp: int = 80
@export var chief_hp: int = 200              ## Baş Körmös (elit)


## Ağaca girmeden önce: canını ve yediği hasarın çarpanını verir. Veri dosyası değişmez
func prepare(enemy: Enemy) -> void:
	enemy.damage_scale = SCALE * strength
	if enemy is KormosChief:
		enemy.max_hp = chief_hp
	elif enemy is KormosYeni and kormos_yeni_hp > 0:
		enemy.max_hp = kormos_yeni_hp
	elif enemy is Kormos:
		enemy.max_hp = kormos_hp
	elif enemy is KormosArcher:
		enemy.max_hp = archer_hp
	elif enemy is Boar:
		enemy.max_hp = boar_hp
