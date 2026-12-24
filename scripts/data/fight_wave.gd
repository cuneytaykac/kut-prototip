class_name FightWave
extends Resource
## Bir dövüşün tek gelişi: kim, nerede (RoomFight yürütür). Her geliş bir kez olur: ya baştan yerinde durur ya da çizgi geçilince gelir.

@export var enemies: Array[PackedScene] = []
@export var spots: PackedVector2Array = []   ## Doluysa oda kurulurken ayakları burada: devriye atar, kendi görüşleriyle fark ederler
@export var past_x: float = 0.0              ## Oyuncu bu çizgiyi geçince gelir
@export var zone: Rect2                      ## Doluysa çizgi yerine: oyuncunun ayağı buraya girince gelir (yüksek oda)
@export var standing: bool = false           ## Alanla: oyuncu orada yere basınca gelir; havadayken, asılıp çıkarken gelmez
@export var lands: PackedVector2Array = []   ## Doluysa gökten tam buralara inerler, oyuncuya göre yer seçmezler
@export var most_left: int = -1              ## Sahada bundan çok düşman varken bekler, azalınca gelir; -1: beklemez
@export var counts_floor: bool = false       ## most_left yalnız floor_y katındakileri sayar: altta bırakılan dalgayı tutmaz
@export var ground: Vector2                  ## Gökten inenler: en sol ve en sağ x
@export var floor_y: float = 240.0           ## Bastıkları zemin
@export var on_foot: Array[PackedScene] = [] ## Aynı anda ekranın kenarından yürüyerek ya da koşarak girenler (okçu, domuz)
@export var foot_side: float = 1.0           ## Hangi kenardan: 1 sağ, -1 sol
@export var takes_extra: bool = false        ## Daha kalabalık tempoda ilk düşmandan fazlası buraya eklenir
@export var guards: int = 0                  ## Bu kadar Körmös savunandır (GuardTrial): tepeye inen olmaz, oyuncunun önüne inen önce seçilir
