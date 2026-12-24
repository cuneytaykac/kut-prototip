class_name GrassSettings
extends Resource
## Çırağa ve dövüşe tepki veren otun bütün sayıları (data/trial/grass.tres). Uzaklık birim, süre saniye.

@export var cover: Dictionary[String, float] = {}        ## LDtk oda adı → toprak zeminin otlu payı; adı yoksa ot yok
@export var clump_count: Vector2i = Vector2i(2, 4)       ## Bir kümedeki öbek
@export var least_gap: float = 14.0          ## Kümeler arasında

@export_group("Yatma")
@export var beat: float = 12.5               ## Doğrulmanın hızı: bir gidiş gelişi 2π / beat
@export_range(0.0, 1.0) var damping: float = 0.34        ## Bir kez ters yöne taşar, sonra durur
@export var run_lean: float = 0.85           ## Koşan oyuncunun yatırdığı (1: yere yatık)
@export var dash_lean: float = 1.0
@export var enemy_lean: float = 0.42
@export var reach: float = 9.0               ## Gövdenin iki yanından bu kadarı değer
@export var step_height: float = 9.0         ## Ayağı bundan yüksekte olan ota değmez
@export var leap_height: float = 58.0        ## Sıçrayış, altındaki otu bu yükseklikten de yatırır

@export_group("Biçme")
@export var stubble: Vector2 = Vector2(1.6, 3.2)         ## Biçilen otun dibinde kalan boy
@export var blade_margin: float = 5.0        ## Kılıcın alanı ota bu kadar yaklaşınca biçer
@export var air_margin: float = 14.0         ## Havadaki vuruşta
@export var pound_mow: float = 24.0          ## Ağır vuruş, çakış, Çakılanlar: bu yarıçap biçilir
@export var pound_reach: float = 60.0        ## Buraya kadar dışarı yatar

@export_group("Ova")
@export var plain_bend: float = 0.45         ## Dash ve sıçrayışta arkadaki ovanın yatışı (çakışınki 0,9)
@export var plain_time: float = 0.75
@export var plain_step: float = 38.0         ## Yolda bu kadar arayla

@export_group("Saman teli")
@export var most_straws: int = 40
@export var straw_life: Vector2 = Vector2(0.45, 0.8)
@export var straw_length: Vector2 = Vector2(2.5, 6.0)
@export var straws_per_cut: float = 0.5      ## Biçilen her birim için
@export var straws_per_wake: float = 0.09    ## Dash'in geçtiği her birim için
