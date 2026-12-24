class_name PropLook
extends Resource
## Yere konan süs: üstüne basılmaz. Aynı türden birkaç resim varsa yerine göre biri seçilir.

@export var kind: String = ""                ## LDtk "Scenery" varlığının Picture alanı (flag, wheel, balbal, grass...)
@export var texture: Texture2D
@export var foot: Vector2 = Vector2.ZERO     ## Yere değen nokta (resmin pikseli)
@export var pixels_per_unit: float = 4.0
@export var frames: int = 1                  ## Yan yana kare sayısı
@export var frame_time: float = 0.1
@export var material: Material               ## Rüzgâr gibi gölgelendirici; boş kalabilir
@export var behind: bool = false              ## Zeminin arkasında durur: çadır, direk ayağı. Basılan ve kırılan şeyler önde kalır
@export var buried: bool = false              ## Toprağın içindedir (kemik, kök): zeminin üstüne, derinlik karartmasının altına çizilir
@export var is_log: bool = false              ## Duvarı kaplayan kütük: el, ayak ve kılıç burada tahtaya değer (Timber)
@export var extra: PropLook                  ## Aynı ayağa bağlı ikinci parça (direğin bezi)
@export var sound: StringName = &""          ## Kırılırken çalan ses (SmashSounds dosyasının adı); kırılmayan süste boş
@export var piece_sound: StringName = &""    ## Kopan parçası yere düşünce çalan ses
