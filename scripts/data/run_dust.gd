class_name RunDust
extends Resource
## Koşunun ve kenara tutunmanın ince tozu (GroundDust; data/player_run_dust.tres)

@export var brake: RunBrake
@export var step_frames: PackedInt32Array = [4, 12, 20, 29, 38, 47]   ## Ayağın yere değdiği kareler; ayak tablosu (FootPlant) varsa o söyler
@export var step: CrumbBurst
@export var skid: CrumbBurst                 ## Frene basınca, gittiği yöne
@export var skid_from: float = 100.0         ## Bu hıza çıkmadan durana fren tozu yok: tuşa bir an dokunmak yeri kazımasın (birim/sn)
@export var edge: CrumbBurst                 ## Kenara tutununca ve üstüne varınca
@export var plain_soil: PackedColorArray     ## Yerin rengi bilinmiyorsa (resimsiz oda)
