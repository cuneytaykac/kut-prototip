class_name WallHoldSettings
extends Resource
## Duvara tutunmanın ve karşıya kopuşun bütün sayıları (data/player_wall_hold.tres). Uzunluklar birim, süreler saniye.
## Hız, yükseklik ve kilit birlikte iki şeyi tutar (tools/check_wall_kick): 112 birimden dar iki duvar arasında yükselerek çıkılır;
## tek duvara geri dönen her seferinde daha alçakta tutunur. Kilit kısalırsa tek duvar tırmanılır.
## Erken basışın süresi zıplamanınkidir (PlayerMovement.jump_buffer_time).

@export_group("Tutunma")
@export var reach: float = 3.0               ## Gövde ile duvar arasındaki en büyük boşluk
@export var foot_height: float = 5.0         ## Ayaktan yukarı bu üç hizada duvar dolu olmalı
@export var shoulder_height: float = 24.0
@export var hand_height: float = 44.0        ## Asılı duruşta yumruğun ortası 44,3
@export var floor_gap: float = 20.0          ## Ayağın altında bundan az boşluk varken tutunulmaz, duvardan sekilmez
@export var drift_time: float = 0.1          ## Duvara çarpıp duran gövde bu kadar daha ona doğru gidiyor sayılır (yön tuşu yokken)
@export var slide_speed: float = 120.0       ## Aşağı basılıyken iniş

@export_group("Kopuş")
@export var speed: float = 170.0             ## Duvardan uzağa
@export var height: float = 48.0
@export var lock_time: float = 0.16          ## Yön tuşu bu süre işlemez
@export var late_time: float = 0.12          ## Duvarı bırakan bu süre içinde zıplarsa yine tam kopar
@export var late_reach: float = 14.0         ## O sırada duvara en çok bu kadar uzak

@export_group("Görüntü")
@export var settle_time: float = 0.06        ## Gövde duvara yanaşana dek çizim önden gider: bu sürede yetişir
@export var stretch_speed: float = 220.0     ## Yumruk oyuğa denk gelince çizimin sağlam taşa kayması: yumruk kapanana dek biter
@export var lean_time: float = 0.067         ## Kopuşta ayaklar bu süre duvarda: gövde uzaktaysa çizim duvara yanaşık kalır, sonra gövdeye döner
@export var lean_gap: float = 5.0            ## Duvar bundan uzaksa ayak yetişmez: kopuş, ayakların ayrıldığı çizimden başlar
@export var scrape_step: float = 10.0        ## İnerken el her bu kadar yolda bir kırıntı koparır

@export_group("Kayanın tepkisi")
@export var touch_steps: int = 2             ## Yumruk da bacaklar da sinyalden bu kadar fizik adımı sonra kapanır, açılır
@export var hold_soles: Vector2 = Vector2(21, 7)     ## Asılıyken iki tabanın gövdenin kökünden yüksekliği
@export var kick_soles: Vector2 = Vector2(21, 6.5)   ## Kopuşta, köküne göre: sinyal ânındaki kök
@export var crack_length: float = 18.0       ## Yumruğun altındaki çatlak (birim)
@export var grip_crumbs: CrumbBurst          ## Yumruğun kopardığı
@export var sole_dust: CrumbBurst            ## Tutunurken tabanların kaldırdığı, ayak başına
@export var scrape_crumbs: CrumbBurst
@export var kick_crumbs: CrumbBurst          ## Ayak başına
