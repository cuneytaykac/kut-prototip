class_name LivingFireSettings
extends FireSettings
## Ateşin görünüş ve ses ekleri. Yanma, vuruş ve alev boyu sayıları FireSettings'te; buradakiler oynanışı değiştirmez.

@export_group("Alev dalgası")
@export var wave_speed: float = 215.0        ## Alev cephesi dash'in başından ucuna bu hızla koşar (birim/sn). Yalnız görüntü
@export var wave_crest: float = 0.3         ## Cephenin tepesi oturduğu boydan bu kadar yüksek
@export var wave_lean: float = 0.4           ## Koşan cephede dillerin geriye yatması
@export var burst_power: float = 2.05        ## Uçtaki patlamanın boyu (1: oturmuş alev)
@export var burst_time: float = 0.26
@export_group("Figürlere vuran ışık")
@export var light_reach: float = 46.0        ## Ateşten bu kadar uzakta söner (birim)
@export var light_strength: float = 1.2
@export_group("Sıcak hava")
@export var haze_height: float = 78.0        ## Zeminden bu yüksekliğe kadar (birim)
@export var haze_shift: float = 1.0          ## En çok kayma (birim)
@export_group("Yanık iz")
@export var scorch_time: float = 2.0         ## Ateş söndükten sonra korun soğuması (sn)
@export_group("Ses")
@export var hum_sound: AudioStream
@export var burst_sound: AudioStream
@export var out_sound: AudioStream
