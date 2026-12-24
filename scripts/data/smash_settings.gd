class_name SmashSettings
extends Resource
## Kırıp parçalamanın bütün sayıları (data/trial/smash.tres). Uzaklık birim, süre saniye.

@export var levels: Array[SmashLevel] = []

@export_group("Parça")
@export var most_pieces: int = 60            ## Ekranda en çok
@export var lifetime: Vector2 = Vector2(0.95, 1.2)
@export var front_time: float = 0.1          ## İlk bu sürede karakterlerin önünde, sonra arkalarında
@export var gravity: float = 760.0
@export var bounce: float = 0.4              ## Sekince kalan dikey hız
@export var drag: float = 0.55               ## Sekince kalan yatay hız
@export var spin: float = 14.0               ## En hızlı dönüş (radyan/sn)
@export var piece_area: float = 60.0         ## Eşyanın bu kadar alanına bir parça (birim kare)
@export var piece_count: Vector2i = Vector2i(6, 12)      ## Eşyanın en az ve en çok parçası

@export_group("Kırılan eşya")
@export var side_speed: Vector2 = Vector2(50, 230)       ## Vuruşun yönüne
@export var rise_speed: Vector2 = Vector2(50, 210)
@export var stump: float = 4.0               ## Dibinden bu kadarı yerinde kalır
@export var stagger_range: float = 40.0      ## Parçanın gittiği yönde bundan yakındaki düşman sersemler
@export var stagger_height: float = 36.0
@export var stagger_time: float = 0.3
@export var stagger_push: float = 10.0
@export var puff: CrumbBurst                 ## Bütün gövdesinden, kendi renginde

@export_group("Çatlak perde")
@export var wall_pieces: int = 16
@export var wall_speed: Vector2 = Vector2(90, 330)
@export var wall_rise: Vector2 = Vector2(20, 230)
@export var wall_puff: CrumbBurst

@export_group("Sıçrayıp çakma")
@export var crack_reach: Vector2 = Vector2(24, 40)       ## Çatlağın iki yana açıldığı yol
@export var landing_reach: Vector2 = Vector2(32, 52)     ## Gökten çakılan düşmanınki: aynı çatlağın genişi
@export var ground_pieces: int = 12
@export var ground_side_speed: Vector2 = Vector2(20, 150)
@export var ground_rise_speed: Vector2 = Vector2(90, 250)
@export var ring: CrumbBurst                 ## İki yana alçaktan savrulan kırıntı ve kül
@export var touchdown: CrumbBurst            ## Boşa atılışın inişi: aynısının küçüğü
@export var enemy_pieces: int = 12           ## Çakışla ölen düşmanın parçası (8–14)
@export var enemy_side_speed: Vector2 = Vector2(30, 210)
@export var enemy_rise_speed: Vector2 = Vector2(60, 260)

@export_group("Odada kalan kırıklar")
@export var most_wall_cracks: int = 24       ## Tutunan yumruğunkiler, odada en çok; dolunca en eskisi, ekranda değilken gider
@export var most_ground_cracks: int = 12     ## Çakışınkiler
@export var same_wall: float = 12.0          ## Eskisinin bu kadar üstünde ya da altında tutunulursa yenisi açılmaz, o büyür
@export var same_ground: float = 24.0        ## Yerde: eskisinin bu kadar yanına çakılırsa
@export var wall_growth: PackedFloat32Array = [1.0, 1.5, 2.0]       ## Duvardaki çatlağın kademe kademe boyu
@export var ground_growth: PackedFloat32Array = [1.0, 1.3, 1.6]     ## yerdekinin; ikisi de aynı sayıda kademe
@export var crack_thickness: PackedFloat32Array = [1.0, 1.35, 1.7]  ## ve ikisinin eni

@export_group("Fark eden düşman")
@export var startle: CrumbBurst              ## İrkilince ayağının dibinden

@export_group("Saplanan ok")
@export var arrow_crumbs: CrumbBurst         ## Saplandığı kayadan, onun renginde
@export var arrow_chips: int = 2             ## Kopardığı topak

@export_group("Kıymık")
@export var chips: int = 5                   ## Taş atarken dibinden, perdeye hafif vuruşta yüzünden
@export var grip_slivers: int = 2            ## Tutunan yumruğun kütükten kopardığı kıymık
@export var kick_slivers: int = 3            ## İten ayağın, ayak başına
@export var blade_slivers: int = 2           ## Kılıcın; ağır vuruşta iki katı
@export var step_chips: int = 3              ## Duvarı iten ayağın kopardığı topak
@export var chip_speed: float = 110.0

@export_group("Kılıç kayaya değince")
@export var blade_crumbs: CrumbBurst         ## Oyuncuya doğru geri sıçrar
@export var heavy_blade_crumbs: CrumbBurst
