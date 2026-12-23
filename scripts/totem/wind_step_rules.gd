class_name WindStepRules
extends Resource
## Yel Adımı'nın sayıları (data/totem/wind_step_rules.tres).

@export_range(1, 5) var hits: int = 1        ## Dash kaç isabette bir dolar. Güçlü gelirse 3
@export var line_stretch: float = 1.6        ## Totem'in doldurduğu dash'in çizgileri bu kat uzun
@export_group("Toz")
@export var ring_grains: int = 64
@export var ring_radius: float = 15.0        ## Halkanın açıldığı yarıçap (birim)
@export var ring_time: float = 0.3
@export var parted_grains: int = 9           ## Dolu dash'te her fizik karesinde ayaktan iki yana açılan kül
