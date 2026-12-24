class_name FeelRules
extends Resource
## Düşen baltanın, atılan arkadaşın ve ağır seslerin bütün sayıları (data/trial/steppe_feel.tres). Süre saniye, uzaklık birim.

@export_group("Düşen balta")
@export var drop_stop: float = 0.12                   ## Balta düşünce oyunun donması
@export var drop_db: float = -9.0
@export var drop_place: Vector2 = Vector2(16, -32)     ## Kıvılcımın yeri: düşmanın ayağına göre, baktığı yönde
@export var drop_sparks: ParrySettings                ## Parry kıvılcımının küçüğü

@export_group("Arkadaşı atılır")
@export var rush_speed: float = 1.5                   ## Koşanın hızı, yürüyüşün katı
@export var rush_time: float = 2.0                    ## Bu sürede hamleye başlayamazsa sırayı bırakır
@export var rush_rest: float = 1.0                    ## Biri atıldıktan sonra bu kadar süre başkası çağrılmaz
@export var rush_ready: float = 0.08                  ## Seçilince hızlanmadan önce yerinde durduğu süre
@export var rush_lean: float = 0.34                   ## Koşarken gövdesinin öne eğilmesi (radyan); kalkarken yarısı kadar geriye
@export var rush_lean_time: float = 0.07
@export var rush_dust: CrumbBurst                     ## Kalkarken
@export var rush_step_dust: CrumbBurst                ## Koşarken her adımda
@export var rush_dust_gap: float = 14.0               ## Koşarken bu kadar yolda bir adım tozu
@export var rush_stamps: Array[AudioStream] = []      ## Ayağını yere vurması
@export var rush_stamp_db: float = -8.0

@export_group("Ağır sesler")
@export var sound_folder: String = "res://assets/audio/heavy"
@export var sounds: Array[SoundSpec] = []
@export var axe_on_hit_db: float = -6.0               ## Balta oyuncuya da değdiyse: can kaybının sesi öne çıksın
@export var fall_sound_time: float = 0.55             ## gok_in, inişten bu kadar önce başlar
@export var pan: float = 0.5                          ## Sesin geldiği yana kayışı (0: ortada, 1: tek kulak)

@export_group("Sert düşman")
@export var guard: GuardRules                         ## Savunan Körmös (deneme, 0 tuşu; data/enemies/kormos_guard.tres)
@export var tough: ToughRules                         ## Körmös'ün kendisiyle aynı dosya (data/enemies/kormos_tough.tres)
