class_name LeapSettings
extends Resource
## Sıçrama taşının bütün sayıları (data/leap_stone.tres). Uzaklık birim, süre saniye.
## İlk atılış dash'in kendi hızı ve süresidir (PlayerDash): burada yazmaz.
## Yükseklik süreye değil alınan yola bağlıdır: hızlı ilk atılışta çabuk yükselir, önündeki kayanın köşesine çarpmaz.

@export_group("Tutması")
@export var reach: float = 16.0              ## Dash, taşın ortasına bundan yakında başlarsa sıçrayış olur
@export var reach_up: float = 72.0           ## Havadaki dash taşın dibinden bu kadar yukarıdan geçse de tutar
@export var reach_down: float = 8.0

@export_group("Boşa: ileri atılış")
@export var distance: float = 176.0          ## Taşın ortasından, taşın dibiyle aynı yükseklikteki inişe
@export var height: float = 50.0             ## Tepesi, taşın dibinden; yolun ortasında
@export var least_rise: float = 20.0         ## Havadan alınca bulunduğu yerden en az bu kadar yükselir
@export var time: float = 0.56               ## Uçuşun süresi
@export var settle_time: float = 0.1         ## Dash hızından uçuş hızına inme

@export_group("Düşmana: üstüne iniş")
@export var target_range: float = 170.0      ## Taşın ortasından basılan yöne: bundan uzaktaki düşmana gitmez
@export var target_level: float = 24.0       ## Düşmanın ayağı taşınkinden en çok bu kadar yukarıda ya da aşağıda. Büyürse taştan taşa zincir, dereye inen düşmana sapar
@export var short_range: float = 40.0        ## Bundan yakına: aynı sıçrayışın kısası
@export var target_time: Vector2 = Vector2(0.28, 0.4)   ## Uçuş: short_range'de ve target_range'de
@export var target_burst: float = 1.2        ## İlk hız, ortalama hızın en çok bu katı: yakındakine bir karede varmaz
@export var target_slope: float = 0.6        ## Tepe, yolun bu katını geçmez: yakındakine dimdik kalkmaz. Uzakta height kadardır
@export var target_gap: float = 12.0         ## Düşmanın bu kadar önüne iner: arkasına düşüp baltasından bedava kurtulmaz
@export var target_speed: float = 900.0      ## Yürüyen düşmanı bundan hızlı kovalamaz (birim/sn)
@export var slam_damage: int = 0             ## İnişteki çakışın hasarı; 0: sıradan çakışınki

@export_group("Kopuş")
@export var hitstop: float = 0.035           ## Çok kısa duraklama
@export var lean: float = 1.6                ## Taşın tepesi geriye bu kadar yatar (birim)
@export var lean_time: float = 0.18          ## Doğrulması
@export var kick: CrumbBurst                 ## Dibinden savrulan kırıntı ve kül
@export var shed: CrumbBurst                 ## Yüzünden dökülen birkaç kırıntı
