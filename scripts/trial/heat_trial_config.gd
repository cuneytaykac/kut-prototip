class_name HeatTrialConfig
extends Resource
## Isı denemesinin BÜTÜN ayarlanabilir sayıları. Tek kopyası scenes/trial/heat_trial_config.tres;
## orada değiştirilen değer sahnenin her yerinde geçerli olur.
## Başlangıç değerleri design/oynanis/tasarim.md 3., 5. ve 7. bölümden; ısı sayıları kalkansız oyuna göre ayarlandı.
## "VARSAYIM" yazanlar tasarımda yok; en sade hâli kondu.

@export_group("Yürüme ve zıplama (bugünkü oyuncuyla aynı)")
@export var max_speed: float = 130.0
@export var ground_accel: float = 1600.0
@export var ground_decel: float = 2000.0
@export var air_accel: float = 1100.0
@export var air_decel: float = 700.0
@export var jump_height: float = 48.0
@export var time_to_apex: float = 0.36
@export var fall_gravity_mult: float = 1.6
@export var jump_cut_mult: float = 0.45
@export var max_fall_speed: float = 380.0
@export var coyote_time: float = 0.10
@export var jump_buffer_time: float = 0.12

@export_group("Atılma (bugünkü oyuncuyla aynı)")
@export var dash_distance: float = 72.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.45
@export var dash_buffer_time: float = 0.10
@export var dash_end_speed_mult: float = 1.0
@export var double_tap_dash: bool = true
@export var double_tap_window: float = 0.22
@export var afterimage_interval: float = 0.03

@export_group("Can (bugünkü oyuncuyla aynı)")
@export var player_max_hp: int = 5
@export var hurt_iframes: float = 0.8
@export var hurt_stun: float = 0.25
@export var hurt_knockback: Vector2 = Vector2(150, -150)
@export var respawn_delay: float = 0.6

@export_group("Vuruşlar")
@export var combo: Array[TrialStrike] = []     ## Üçlü kombo, sırayla
@export var heavy: TrialStrike                 ## Basılı tutunca ağır vuruş
@export var quench: TrialStrike                ## Akkorken basılı tutunca su verme (damage = taban hasar)
@export var attack_buffer_time: float = 0.20
@export var combo_grace: float = 0.25
@export var hold_time: float = 0.35            ## Ağır vuruş ve su verme için basılı tutma süresi

@export_group("Isı")
@export var heat_max: float = 100.0            ## Bu değerde akkor olur
@export var red_threshold: float = 40.0        ## Kızıl bu değerde başlar
@export var tip_glow_start: float = 20.0       ## Kılıcın ucu bu değerde belli belirsiz kızarır (yalnız görünüş)
@export var idle_delay: float = 2.0            ## Bu kadar isabet yoksa soğumaya başlar
@export var idle_cooling: float = 12.0         ## Saniyede düşen ısı
@export var hurt_heat_loss: float = 30.0

@export_group("Akkor")
@export var white_duration: float = 6.0
@export var white_damage_bonus: int = 1        ## Akkorken her vuruşa eklenen hasar
@export var white_hurt_loss: float = 2.0       ## Akkorken darbe yiyince giden süre
@export var white_enter_freeze: float = 0.12   ## Akkor girişindeki donma (VARSAYIM: süresi tasarımda yok)
@export var white_warning_time: float = 1.5    ## Son bu kadar saniyede kılıç titreşir
@export var dash_cut_damage: int = 1
@export var dash_cut_hitstop: float = 0.045

@export_group("Su verme")
@export var quench_damage_per_second: int = 1  ## Kalan her TAM saniye için eklenen hasar
@export var heat_after_quench: float = 40.0
@export_range(0.0, 1.0) var quench_flash: float = 0.55  ## Ekran ağarmasının gücü (0 = yok)
@export var quench_flash_time: float = 0.18

@export_group("Körmös")
@export var kormos_max_hp: int = 7
@export var kormos_damage: int = 1
@export var kormos_sight: Vector2 = Vector2(150, 40)   ## Oyuncuyu gördüğü yatay ve dikey uzaklık
@export var kormos_patrol_speed: float = 30.0
@export var kormos_patrol_range: float = 40.0
@export var kormos_telegraph_time: float = 0.45
@export var kormos_lunge_speed: float = 550.0
@export var kormos_lunge_time: float = 0.28
@export var kormos_recover_time: float = 0.70
@export var kormos_cooldown: float = 0.5
@export var kormos_knockback_mult: float = 0.6
@export var kormos_gravity: float = 900.0

@export_group("Dalga")
@export var max_attackers: int = 2             ## Aynı anda en çok kaç körmös saldırır
@export var respawn_time: float = 1.0          ## Ölen körmösün yerine yenisi gelene kadar
@export var min_spawn_distance: float = 130.0  ## Yeni körmös oyuncuya bundan yakın doğmaz

@export_group("Diğer")
@export var screen_shake: bool = true
@export_range(-40.0, 6.0) var volume_db: float = -4.0
