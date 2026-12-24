class_name FeelRules
extends Resource
## Bozkır denemesinin 2-4 tuşlarının ve ağır seslerin bütün sayıları (data/trial/steppe_feel.tres). Süre saniye, uzaklık birim.

@export_group("Tuş işareti")
@export var stone_near: Vector2 = Vector2(96, 60)     ## Oyuncu taşa bu kadar yaklaşınca çıkar
@export var stone_sign: Vector2 = Vector2(0, -56)     ## Levhanın alt ortası, taşın ayağına göre
@export var quiet_range: float = 130.0                ## Bu kadar yakında düşman varken taşınki çıkmaz
@export var axe_near: Vector2 = Vector2(60, 40)
@export var axe_sign: Vector2 = Vector2(0, -46)       ## Oyuncunun ayağına göre: başının üstü
@export var axe_bright: float = 0.4                   ## Baltanın inmesine bu kadar kala parlar
@export var sign_light: Color = Color(1.0, 0.925, 0.77)
@export var sign_dim: Color = Color(0.24, 0.2, 0.19)
@export var sign_dark: Color = Color(0.12, 0.08, 0.06)
@export var sign_glow: Color = Color(1.0, 0.77, 0.38)

@export_group("Fren ve toz")
@export var brake: RunBrake
@export var step_frames: PackedInt32Array = [4, 12, 20, 29, 38, 47]   ## Koşuda ayağın yere değdiği kareler
@export var step_dust: CrumbBurst
@export var brake_dust: CrumbBurst
@export var edge_dust: CrumbBurst                     ## Kenara tutununca ve üstüne varınca

@export_group("Hızlı karşılık")
@export var drop_stop: float = 0.12                   ## Balta düşünce oyunun donması
@export var drop_db: float = -9.0
@export var drop_place: Vector2 = Vector2(16, -32)     ## Kıvılcımın yeri: düşmanın ayağına göre, baktığı yönde
@export var drop_sparks: ParrySettings                ## Parry kıvılcımının küçüğü

@export_group("Ağır sesler")
@export var sound_folder: String = "res://assets/audio/heavy"
@export var sounds: Array[SoundSpec] = []
@export var axe_on_hit_db: float = -6.0               ## Balta oyuncuya da değdiyse: can kaybının sesi öne çıksın
@export var fall_sound_time: float = 0.55             ## gok_in, inişten bu kadar önce başlar
@export var pan: float = 0.5                          ## Sesin geldiği yana kayışı (0: ortada, 1: tek kulak)
