class_name KormosStats
extends EnemyStats
## Körmös'ün dövüş sayıları (data/enemies/kormos.tres). Kaynak: design/oynanis/tasarim.md, 8. bölüm.
## Süreler saniye, uzaklıklar birim; uzaklık düşmanın ortasından ölçülür.

@export_group("Yürüyüş")
@export var walk_speed: float = 60.0            ## Adımlar hıza kendiliğinden uyar
@export var sight_range: float = 150.0
@export var attack_cooldown: float = 0.2        ## Hamle arası: yürür ya da bekler
@export var ally_spacing: float = 24.0          ## Önündeki Körmös'e bundan çok sokulmaz, üst üste binmezler (0: kapalı)
@export var back_off_share: float = 0.6         ## Yer açmak için geri adımı, yürüyüşün oranı (FightRanks)
@export var keeps_ledge: bool = false           ## Zeminin bittiği yere yürümez; altındakine balta sallamaz (Kül Bozkırı denemesi)

@export_group("Diz boyu basamak")
@export var step_height: float = 0.0            ## Savaşta bu kadar yükseğe sıçrar, bu kadar alçağa iner. 0: kapalı (ana oyun)
@export var step_run: float = 22.0              ## Basamağa bu kadar kala sıçrar
@export var step_clearance: float = 5.0         ## Ayağı basamağı bu kadar aşar
@export var step_inset: float = 6.0             ## Kenarından bu kadar içeri iner
@export var step_off_speed: float = 60.0        ## İnerken kenardan bu hızla kopar: boşlukta yürümesin (birim/sn)
@export var step_crouch_time: float = 0.22      ## Sıçramadan önce çömelir
@export var step_land_time: float = 0.16        ## Yere basınca dizini büker
@export var step_cooldown: float = 0.35         ## Yere bastıktan sonra en az bu kadar hamle yapmaz

@export_group("Balta")
@export var axe_trigger_range: float = 34.0     ## Oyuncu önünde bundan yakınsa baltayı kaldırır
@export var axe_reach: Vector2 = Vector2(40, 45) ## Önde erişim ve yerden yükseklik
@export var axe_high_time: float = 0.033       ## DENEME: vuruşun bu kadarı axe_reach yüksekliğinde, kalanı alçak
@export var axe_low_height: float = 15.0        ## Balta yerdeyken alanın yüksekliği. Eski hâl: 45
@export var axe_damage: int = 1
@export var axe_raise_time: float = 0.45        ## Hazırlığın ilk bölümü: kaldırır
@export var axe_hold_time: float = 0.15         ## Hazırlığın sonu: donar
@export var axe_active_time: float = 0.1
@export var axe_stuck_time: float = 0.6         ## Toparlanmanın ilk bölümü: balta saplı
@export var axe_pull_time: float = 0.2          ## Toparlanmanın sonu: söker

@export_group("Vurulunca")
@export var flinch_time: float = 0.12           ## Hafif vuruşta irkilme; hamle kesilmez
@export var stagger_time: float = 0.3           ## Ağır vuruşta sersemleme; hamle kesilir
@export var stagger_knockback: float = 150.0    ## İtişi bundan güçlü vuruş ağır sayılır (kombo 3, ağır vuruş, çarpış)
@export var push_friction: float = 480.0        ## İtilince yavaşlama: hafifte 2, ağırda 17–20 birim kaydırır
