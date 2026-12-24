class_name StepRules
extends Resource
## Çırağın adım sesi, sayıları (data/player_steps.tres)

@export var sets: Array[StepSet] = []        ## Karar bekleyen takımlar; yenisi buraya bir satır
@export var choice: int = 0                  ## Oyun bununla açılır (sets içindeki sırası)
@export_group("Sayılar")
@export var step_db: float = 0.0             ## "Hâlâ gür" denirse yalnız bu iner; takımlar arası denge dosyaların kendisindedir
@export var settle_db: float = -3.0          ## Ara vermeden süren koşuda, settle_after adımdan sonra
@export var settle_after: int = 3
@export var rest_time: float = 0.5           ## Bu kadar adım yoksa koşu baştan sayılır (sn)
@export var memory: int = 3                  ## Son bu kadar adımın sesi dönmez; çeşidin yarısını geçmez
@export var pitch_spread: float = 0.05       ## Her adımda perde en çok bu oranda oynar
@export var volume_spread: float = 1.5       ## Gürlük en çok bu kadar (dB): art arda aynı duyulmasın
