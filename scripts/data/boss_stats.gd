class_name BossStats
extends Resource
## 4.9 — Büyük İye (boss) değerleri. Orman İyesi: data/bosses/forest_spirit.tres
## Tasarım: "Orman İyesi ve Diyaloglar — Tasarım" tuvali (arena, saldırılar, gösterge).

@export var display_name: String = "Orman İyesi"
@export var wake_x: float = 320.0             ## Oyuncu bu x'i geçince uyanır

@export_group("Kara İz katmanı")
@export var layer_max: int = 12
@export var regrow_to: int = 6                ## Arındırma penceresi kaçarsa katman buraya örülür
@export var crack_breaker_bonus: int = 1      ## Çatlak Kıran: pencerede vuruş başına ek katman hasarı

@export_group("Döngü")
@export var idle_time: float = 1.0
@export var idle_time_low: float = 0.7        ## Katman yarının altındayken
@export var contact_damage: int = 1

@export_group("Kök Süpürme")
@export var sweep_telegraph: float = 0.7
@export var sweep_strike: float = 0.35
@export var sweep_reach: float = 200.0
@export var sweep_height: float = 14.0
@export var sweep_window: float = 1.3
@export var sweep_damage: int = 1
@export var sweep_corruption: int = 6

@export_group("Kara Sis Yere Vuruşu")
@export var slam_telegraph: float = 0.9
@export var slam_rise: float = 8.0
@export var slam_impact_half: float = 56.0    ## Gövdenin iki yanındaki çarpma alanı
@export var wave_speed: float = 200.0
@export var slam_window: float = 1.5
@export var slam_damage: int = 1
@export var slam_corruption: int = 10

@export_group("Arındırma")
@export var stagger_time: float = 0.5
@export var purify_window: float = 4.0
@export var mist_hook_window_mult: float = 1.5  ## Sis Kancası: pencere uzar
@export var purify_cost: int = 3                ## Kut Kıvılcımı
@export var calm_time: float = 1.2
@export var kut_essence_reward: int = 5         ## Kut Yankısı
