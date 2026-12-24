class_name GroundLook
extends Resource
## Zeminin resimleri. Yalnız top ve body şart; boş bırakılan parça çizilmez. Şeritler yana (yan yüzler aşağı) döner.

@export var top: Texture2D                   ## Basılan üst kenar
@export var body: Texture2D                  ## Dolgu, güneş gören hâli; iki yöne döner
@export var body_dark: Texture2D             ## Toprağın altındaki hâli; aşağı indikçe üstüne biner
@export var pixels_per_unit: float = 4.0
@export var rise: float = 0.0                ## Üst resmin, basılan çizginin üstünde kalan payı (birim)
@export var cracked_top: Texture2D           ## IntGrid 2: çatlak taban (kuru dere)

@export_group("Kenarlar")
@export var left: Texture2D                  ## Sola bakan yan yüz
@export var right: Texture2D
@export var left_dark: Texture2D
@export var right_dark: Texture2D
@export var side_inset: float = 0.0          ## Dolgu açık kenarlardan bu kadar içeride biter: düz hücre kenarı görünmesin
@export var top_inset: float = 0.0
@export var bottom_inset: float = 0.0
@export var bottom: Texture2D                ## Havada duran parçanın altı
@export var overhang: float = 3.0            ## Yan yüz ve dudağın dışarı taşan payı (birim)
@export var bottom_rise: float = 10.0        ## Alt resmin parçanın içinde kalan payı
@export var left_lips: Array[Texture2D] = [] ## Üst kenarın yar başındaki ucu; birkaçı sırayla
@export var right_lips: Array[Texture2D] = []
@export var left_heaps: Array[Texture2D] = []    ## Duvar dibine yığılan kül: duvar solda
@export var right_heaps: Array[Texture2D] = []
@export var heap_spot: Vector2 = Vector2(-2, -7.25)   ## Duvar soldayken sol üst köşesi, duvar dibine göre; sağda aynalanır

@export_group("Koyulma")
@export var dark_by_row: PackedFloat32Array = [0.0, 0.0, 0.2, 0.75, 1.0]    ## Koyu hâlin opaklığı; sondan ikinci asıl zemin çizgisi, öncekiler birer hücre yukarısı
@export var shade_by_depth: PackedFloat32Array = [1.0, 1.0, 0.9, 0.8, 0.72, 0.66, 0.62]  ## Asıl zeminin altında, üstteki dolu hücre sayısına göre ışık

@export var depth_color: Color = Color(0, 0, 0, 0)     ## Havadan uzaklaştıkça toprağın üstüne binen renk; saydamsa yok
@export var depth: Vector2 = Vector2(6.5, 75)          ## Başladığı ve tam olduğu uzaklık (birim)

@export_group("Tek sıra basamak")            ## İki ucu ve altı boş, en çok 4 hücrelik basamak dolguyla değil tek resimle çizilir
@export var rock_steps: Array[Texture2D] = []    ## Kaya çıkıntısının altı: 2, 3, 4 hücrelik; üstünü kabuk örter
@export var rock_step_spot: Vector2 = Vector2(-2, 3)
@export var plank_steps: Array[Texture2D] = []   ## Tahta sahanlık: 2, 3, 4 hücrelik (GroundSteps.is_plank)
@export var plank_step_spot: Vector2 = Vector2(-1.25, -2.25)

@export_group("Arka duvar")
@export var back: Texture2D                  ## IntGrid 3: çukurun gerisi, basılmaz
@export var back_lip: Texture2D
@export var back_lip_rise: float = 3.5
