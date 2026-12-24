class_name AxeGlintLook
extends Resource
## Karşılık baltasının parlaması (AxeGlint). Renk Körmös'ün yanan gözünün en parlak yeri: beyaza yakın, yeni renk değil.

@export var time: float = 0.32               ## Kalkarken yanıp söner (sn)
@export var hold: float = 0.2                ## Bu kadarı en parlak
@export var core: Color = Color(0.745, 1.0, 0.98)
@export var halo: Color = Color(0.745, 1.0, 0.98, 0.6)
@export var halo_width: float = 8.0          ## Resmin pikseli (8'i bir birim)
@export var blades: Array[Rect2] = []        ## Vuruşun her karesinde balta ağzının kutusu, karenin sol üstüne göre
