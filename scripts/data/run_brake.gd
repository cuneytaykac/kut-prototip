class_name RunBrake
extends Resource
## Koşarken dönüşün ve duruşun freni: iniş klibinin çömelen kareleriyle. Yalnız görüntü; hız ve kontrol aynıdır.

@export var clip: StringName = &"jump_land"
@export var skid_frame: int = 3              ## Kayarken: dizler kırık, yere basar
@export var rise_frame: int = 4              ## Dururken doğruluşu
@export var ease_clip: StringName = &"run_start"   ## Koşudan frene ara duruş: eller tek karede aşağı inmesin
@export var ease_frame: int = 1
@export var ease_time: float = 0.033         ## Ara duruşun süresi, frenin içinden (sn); 0: yok
@export var skid_time: float = 0.06          ## Duruşta ara duruştan sonra, doğrulmadan önce (sn)
@export var stop_time: float = 0.14          ## Duruşun tamamı (sn)
@export var push_frame: int = 1              ## Dönünce run_start bu kareden: yeni yöne iter
@export var run_frame: int = 8               ## Kalkıştan sonra koşu, itişin karesinden girer

@export_group("Koşudan çıkışta ara kare")      ## Kolları kapalı koşu karesi: el tek karede uzağa sıçramasın. Yalnız görüntü
@export var close_time: float = 0.017        ## Ekranda kalışı (sn); 0: yok
@export var fall_close: PackedInt32Array     ## Düşerken: koşunun her karesinden hangisine geçilir; -1: el zaten yakın, doğrudan
@export var heavy_close: PackedInt32Array    ## Yürürken ağır vuruşun hazırlığına girerken
