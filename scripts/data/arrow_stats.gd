class_name ArrowStats
extends Resource
## Okun sayıları (data/enemies/kormos_arrow.tres). Süreler saniye, uzaklıklar birim.

@export var speed: float = 320.0
@export var damage: int = 1
@export var reach: float = 520.0                ## Bir şeye değmeden bu kadar uçar
@export var stick_time: float = 1.5             ## Duvarda saplı kalır, sonra söner
@export var fade_time: float = 0.25
@export var trail_length: float = 15.0          ## Okun dibinden geriye turkuaz iz
@export var trail_width: float = 0.75
@export var trail_color: Color = Color(0.15, 0.745, 0.77)
@export var trail_light: Color = Color(0.745, 1.0, 0.98)
@export var spark_burst: DustBurst              ## Karşılanınca saçılan soğuk kıvılcım
