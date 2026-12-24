class_name SoundSpec
extends Resource
## Bir sesin çalınışı: dosyaları <ad>_1.wav, <ad>_2.wav... (VariedSound)

@export var kind: StringName
@export var volume_db: float = 0.0
@export var pitch_spread: float = 0.04
@export var volume_spread: float = 0.0
@export var voices: int = 1                  ## Aynı anda en çok; fazlası en eskisini keser
