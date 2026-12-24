class_name ArcherStats
extends EnemyStats
## Okçu Körmös'ün dövüş sayıları (data/enemies/kormos_archer.tres). Süreler saniye, uzaklıklar birim.

@export_group("Yürüyüş")
@export var walk_speed: float = 60.0            ## Yalnız menzile girmek için; geri kaçmaz
@export var stop_range: Vector2 = Vector2(110, 170) ## Durduğu uzaklık: her okçu bu aralıktan birini tutar, uzağından atmaz
@export var level_range: float = 24.0           ## Oyuncunun ayağı bundan alçakta ya da yüksekteyse yürümez, atmaz: ok düz uçar

@export_group("Atış")
@export var draw_time: float = 0.8              ## Hazırlık: diz çöker, gerer. İsabet yerse kesilir
@export var loose_time: float = 0.06
@export var recover_time: float = 0.64          ## Toparlanma; açığı
@export var attack_cooldown: float = 0.3
@export var cooldown_spread: float = 0.0        ## Bekleme her atışta en çok bu kadar uzar: aynı tempoda kıpırdayana hep aynı anda denk gelmesin
@export var muzzle: Vector2 = Vector2(31, -27.5) ## Okun ucu, köke göre (bakılan yönde)
@export var arrow: ArrowStats

@export_group("Nişan")                          ## Kapalıysa ok hep düz uçar (level_range geçerli). Farkındalık da ister
@export var aims: bool = false                  ## Oyuncu hangi yükseklikteyse, yerde ya da havada, oraya atar
@export var aim_limit: float = 60.0             ## Yukarı ve aşağı en çok (derece); daha dikteki için açı bulacağı yere yürür
@export var lock_time: float = 0.25             ## Atıştan bu kadar önce kilitlenir: çizgi belirir, açı artık değişmez
@export var lead_speed: float = 130.0           ## Varacağı yer hesaplanırken oyuncunun hızı en çok bu sayılır (koşusu)
@export var line_length: float = 50.0           ## Kilit çizgisi
@export var stand_reach: float = 120.0          ## Atamıyorsa kendi zemininde bu kadar öteye dek yer arar

@export_group("Vurulunca")
@export var hurt_time: float = 0.3              ## Her isabet hamlesini keser
@export var push_friction: float = 480.0
