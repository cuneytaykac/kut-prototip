class_name RunBrake
extends Resource
## Koşarken dönüşün ve duruşun freni: iniş klibinin çömelen kareleriyle. Yalnız görüntü; hız ve kontrol aynıdır.

@export var clip: StringName = &"jump_land"
@export var skid_frame: int = 3              ## Kayarken: dizler kırık, yere basar
@export var rise_frame: int = 4              ## Dururken doğruluşu
@export var skid_time: float = 0.06          ## Duruşta doğrulmadan önce (sn)
@export var stop_time: float = 0.14          ## Duruşun tamamı (sn)
@export var push_frame: int = 1              ## Dönünce run_start bu kareden: yeni yöne iter
@export var run_frame: int = 8               ## Kalkıştan sonra koşu, itişin karesinden girer
