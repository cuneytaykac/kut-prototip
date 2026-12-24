class_name ToughRules
extends Resource
## Sert düşman, oyunun kendi hâli (data/enemies/kormos_tough.tres): kalkan balta iner, vurulan Körmös borçlanır, balta yerde az kalır.
## Süre saniye, uzaklık birim.

@export var is_on: bool = true                ## false: 24 Aralık öncesinin yumuşak Körmös'ü, her odada birden

@export_group("Borç")
@export var answer_time: float = 0.5         ## Borçlunun baltası bu kadar sonra iner
@export var debt_time: float = 1.0           ## Borç, son vuruştan bu kadar sonra düşer
@export var answer_range: float = 48.0       ## Oyuncu yatayda bundan uzaksa borçlu önce yürür

@export var glint: AxeGlintLook              ## Borçlunun kalkan baltası parlar; boşsa parlamaz

@export_group("Açık pencere")
@export var stuck_time: float = 0.4          ## Balta saplı
@export var pull_time: float = 0.15          ## Söküş

@export_group("Kalkmış balta")
@export var drop_share: float = 0.0          ## Kombonun sert vuruşu baltayı hazırlığın yalnız bu ilk payında düşürür. 0: hiç; 1: hep
@export var push: float = 80.0               ## Vuruşun itişi en çok bu: balta oyuncuya yetişsin
@export var shake: float = 2.0               ## Gövde resminin kayması
@export var shake_time: float = 0.08
@export var eye_light: float = 1.8           ## Vurulunca gözün parlaması (kat)

@export_group("Sıra")
@export var attackers: int = 3               ## Aynı anda saldıran; tempodaki daha büyükse o kalır
@export var last_life: int = 1               ## Oyuncunun canı bu kadar ya da azsa sıra yavaşlar; 0: kapalı
@export var last_attackers: int = 1
@export var last_gap: float = 0.8            ## O sırada iki isabetin arası


func tuned_attackers(tempo: FightTempo, hp: int) -> int:
	return last_attackers if hp <= last_life else maxi(tempo.max_attackers, attackers)


func tuned_gap(tempo: FightTempo, hp: int) -> float:
	return maxf(tempo.hit_gap, last_gap) if hp <= last_life else tempo.hit_gap
