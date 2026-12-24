class_name LedgeClimbSettings
extends Resource
## Asılıp çıkmanın bütün sayıları (data/player_ledge.tres). Uzunluklar birim, süreler saniye.

@export_group("Koşullar")
@export var min_height: float = 36.0        ## Köşe ayaktan en az bu kadar yukarıda
@export var max_height: float = 46.0        ## Köşe ayaktan en çok bu kadar yukarıda; asılı karenin boyu
@export var reach: float = 3.0              ## Gövdenin önü ile köşe arasındaki en büyük boşluk
@export var min_drift_speed: float = 20.0   ## Yön tuşu yoksa köşeye doğru en az bu hızla gidiyor olmalı
@export var min_drop: float = 50.7          ## Köşe, oyuncunun altındaki zeminden en az bu kadar yüksekte. Zıplamanın tepesinin (50,3) hemen üstü: zıplayarak çıkılan yere asılınmaz
@export var min_thickness: float = 4.0      ## Bundan ince platform görülmeyebilir (yoklama ışınlarının aralığı)

@export_group("Süre")
@export var climb_time: float = 0.365       ## Çıkışın tamamı (klibin süresi)
@export var input_time: float = 0.32        ## Yürüme, zıplama ve dash bu andan sonra çıkışı bitirir
@export var grab_time: float = 0.02         ## Ellerin kenara değdiği an (toz)
@export var body_time: float = 0.295        ## Gövdenin üste vardığı an
@export_range(0.1, 0.9) var rise_share: float = 0.7 ## Gövde bu sürenin ne kadarında yükselir; kalanında içeri geçer

@export_group("Adalet")
@export var is_safe: bool = false           ## Çıkarken ve sonraki safe_after boyunca darbe işlemez: o sırada ne dash ne parry vardır
@export var safe_after: float = 0.1

@export_group("Çizim")
@export var stand_inset: float = 9.9        ## Bitişte ayağın köşeden içeri uzaklığı; klibin kökü
@export var first_pose: Vector2 = Vector2(-3.4, 45.6) ## İlk karede çizilen gövdenin köşeye göre yeri
@export var blend_time: float = 0.06        ## Oyuncunun yerinden ilk kareye yumuşak geçiş (ilk karenin süresi)
