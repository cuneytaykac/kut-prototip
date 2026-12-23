class_name SwordFireSettings
extends LivingFireSettings
## Kılıçtaki ateşin sayıları (Gün boyu; kombo ve ağır vuruş yuvaları). Yanma, iz ve ışık sayıları FireSettings ile LivingFireSettings'te.

@export_group("Yanan namlu")
@export var blade_rate: float = 230.0        ## Namludan saniyede kopan alev
@export var blade_rise: float = 78.0         ## Alevin yükselişi (birim/sn)
@export var blade_size: float = 2.7          ## Kopan alevin yarıçapı (birim)
@export var drip_rate: float = 16.0          ## Uçtan saniyede damlayan kor
@export var charge_power: float = 1.45       ## Ağır vuruş hazırlanırken alev bu katına çıkar
@export_group("Hilal")
@export var crescent_time: float = 0.34      ## Savuruşun alevinin ömrü (sn)
@export var crescent_lick: float = 15.0      ## Yolun dışına uzanan dillerin boyu (birim)
@export_group("Yelpaze")
@export var fan_reach: float = 70.0          ## 3. vuruşta öne açılan alevin boyu (birim)
@export var fan_time: float = 0.55
@export var hit_reach: float = 36.0          ## İsabette patlayan alev topunun yarıçapı (birim)
@export var hit_time: float = 0.4
@export_group("Duvar")
@export var surge_length: float = 60.0       ## Alevin yerde koştuğu yol (birim); hızı wave_speed
@export var surge_from: float = 14.0         ## Çırağın bu kadar önünden başlar: kılıcın indiği yer
@export var surge_front: float = 9.0         ## Figürlerin önünden geçen alçak sıranın en çok boyu (birim)
@export_group("Kılıç sesi")
@export var swing_sound: AudioStream
@export var wall_sound: AudioStream
