class_name ParrySettings
extends Resource
## Parry denemesinin bütün sayıları (data/player_parry_hard.tres: oyunun kullandığı sert his; data/player_parry.tres: normal); karşılanan düşmanınkiler de burada.
## Süreler saniye, uzaklıklar birim. Dosyada yazmayan değer buradaki varsayılandır.
## İki his yalnız çarpmanın ağırlığında ayrılır: pencere, ceza ve sersemlik aynı kalmalı.
## Düşman başkasını isteyebilir: EnemyStats.parry_feel; boşsa sert.

@export_group("Pencere")
@export var windows: PackedFloat32Array = [0.2, 0.1, 0.06] ## Art arda boşa basışta sırayla daralır; sonuncusu kalıcı
@export var forgive_time: float = 0.5          ## Son basıştan bu kadar sonra (ya da başarıda) pencere yine tam
@export var miss_lock: float = 0.1             ## Boşa çıkan pencereden sonra vuruş bu kadar bekler
@export var parry_locks: PackedFloat32Array = [0.1, 0.3, 0.45] ## Parry'nin kendi beklemesi: art arda boşa basışta uzar, tuşu ezmek kazandırmasın
@export var buffer_time: float = 0.1           ## Dash ya da isabet karelerinde basılan tuşu hatırla
@export var protect_time: float = 0.15         ## Başarıdan sonra hiçbir yönden hasar alınmaz

@export_group("Çarpma")
@export var hitstop: float = 0.13
@export var shake: float = 3.0
@export var shake_time: float = 0.1
@export var shake_push: bool = false           ## Açık: görüntü önce vuruş yönünde itilir, sallanarak söner; kapalı: rastgele titreşim
@export var slide: float = 3.5                 ## Çırağın geri kayması
@export var slide_dust: DustBurst              ## Kayarken ayağından kalkan toz (boş: yok)
@export var contact: Vector2 = Vector2(13, -38) ## Silahların değdiği yer, ayağa göre (bakılan yönde)

@export_group("Karşılık")
@export var riposte_gap: float = 33.0          ## Karşılık vuruşu düşmana bu kadar sokulur
@export var riposte_max_speed: float = 320.0
@export var riposte_lead: float = 0.0          ## Hâlâ geri savrulan düşmanın bu kadar sonraki yeri hesaba katılır (sn)

@export_group("Karşılanan düşman")
@export var stagger_time: float = 1.9           ## Tam kombo + ağır vuruş sığar: hemen başlayana 1,48, 0,25 sn gecikene 1,73 sn gerekir
@export var push: float = 12.0                 ## Geri itilme
@export var push_dust: DustBurst               ## İtilirken ayağından kalkan toz (boş: yok)
@export var enemy_flash: float = 0.0           ## Donmanın başında düşmandaki beyaz parlamanın süresi (0: yok); hasar parlaması 0,12 ve sönerek
@export var clash_gap: Vector2 = Vector2(27, 32) ## Çarpma karesinde iki gövdenin en az ve en çok arası: silahlar değsin
@export_range(0.0, 1.0) var hit_push_share: float = 0.3 ## Sersemken yediği vuruş onu bu oranda iter: erişimden çıkmasın

@export_group("Çizim")
@export var raise_time: float = 0.016          ## Kılıç kalkarken görünen ara kare
@export var release_time: float = 0.07         ## Pencere ya da donma bitince beklemeye dönüş karesi

@export_group("Kıvılcım")
@export var grain_count: int = 18
@export var streak_count: int = 6              ## Sıcak çizgiler
@export var spark_speed: Vector2 = Vector2(50, 210)
@export var spark_lifetime: Vector2 = Vector2(0.14, 0.34)
@export var spark_spread: float = 80.0         ## Yelpazenin yarısı (derece); ortası yukarı
@export var flash_radius: float = 5.0
@export var flash_time: float = 0.08

@export_group("Ses")
@export var clash_sounds: Array[AudioStream]   ## En az iki: aynısı üst üste gelmez
@export var clash_db: float = -4.0
@export var swing_db: float = -20.0
@export var pitch_spread: float = 0.04


## Sürtünmeyle dururken tam bu kadar yol alan ilk hız (hız her fizik karesinde önce düşer, sonra yürür)
static func launch_speed(distance: float, friction: float) -> float:
	var half := friction / Engine.physics_ticks_per_second / 2.0
	return half + sqrt(2.0 * friction * distance + half * half)
