class_name GuardPieceClip
extends Resource
## Savunan Körmös'ün dağ parçasının bir klipteki katmanı: gövde sayfasıyla aynı sütun, satır ve kare numarası; hücresi küçük, yerini offset verir.
## tools/pack_guard_piece.py yazar.

@export var pose: NodePath                   ## Figure altındaki duruş (Stance, Walk, ...)
@export var stone: Texture2D                 ## Taş: tek başına korları sönmüş hâl
@export var glow: Texture2D                  ## Kor: yalnız ışıyan pikseller, taşın tam üstüne
@export var hframes: int = 1
@export var vframes: int = 1
@export var offset: Vector2                  ## Resim pikseli, ayağa göre (centered kapalı)
@export var shoulders: PackedVector2Array    ## Her karede parçanın ortası (resim pikseli, ayağa göre; sola bakarken)
@export var laid: PackedInt32Array           ## Parçanın geriye yatık durduğu kareler: kırılırsa yarılar 90° dönük başlar
