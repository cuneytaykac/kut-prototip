class_name FireSettings
extends Resource
## Ateşin sayıları (Gün boyu): yerdeki iz ve tutuşan düşman.

@export_group("İz")
@export var burn_time: float = 1.5           ## Bir noktanın tutuşmasından sönmesine (sn)
@export var fade_time: float = 0.5           ## Bunun son bölümü: alev alçalır; yarısından sonra artık yakmaz
@export var flame_height: float = 31.0       ## Oturmuş alevde en uzun dillerin boyu (birim; çırak 37)
@export var flare: float = 1.5               ## Dash geçer geçmez parlama: boy bu katına çıkar
@export var flare_time: float = 0.25         ## Parlamanın süresi (sn); sonra oturur
@export var front_height: float = 7.0        ## Düşmanın ve çırağın önünden geçen alçak sıra: gözleri ve baltayı örtmesin
@export var touch_height: float = 9.0        ## Zeminden bu kadar yükseğe değen tutuşur
@export var drop_rate: int = 5               ## Dash'in her fizik karesinde dökülen damla
@export var tail_time: float = 0.32          ## Dash boyunca kından savrulan alev kuyruğunun ömrü (sn)
@export var tail_height: float = 17.0        ## Kuyruğun kabarması (birim)
@export var drop_gravity: float = 900.0
@export var fall_limit: float = 240.0        ## Bu kadar altta zemin yoksa damla kaybolur
@export_group("Tutuşan düşman")
@export var body_burn_time: float = 2.0      ## Düşmanın üstündeki alevin toplam süresi (sn). Bu dolmadan başka iz onu yeniden tutuşturmaz
@export var body_fade_time: float = 0.5      ## Bunun son bölümü: alev alçalıp söner; ölünce de bu sürede söner
@export var body_burst: float = 1.6          ## Tutuştuğu an alev bu kat uzun parlar
@export var body_burst_time: float = 0.15    ## Patlamanın süresi (sn); sonra oturur
@export var body_height: float = 24.0        ## Sırttaki yelenin boyu (birim)
@export var hit_damage: int = 1              ## Her yanık vuruşu
@export var hit_count: int = 3               ## İlki değdiği an
@export var hit_interval: float = 1.0        ## Vuruşların arası (sn)
@export var body_spots: BurnSpots            ## Alevlerin gövdedeki yeri
@export_group("Ses")
@export var pour_sound: AudioStream
@export var ignite_sound: AudioStream
