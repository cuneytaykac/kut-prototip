class_name AnvilRules
extends Resource
## Örs'ün görünüş sayıları (data/totem/anvil_rules.tres). Hasarı kombonun son vuruşundan gelir.

@export var iron_color: Color = Color(1.0, 0.6, 0.24)    ## Kızaran gövdenin rengi (kendi rengiyle çarpılır)
@export var glow_color: Color = Color(0.3, 0.03, 0.0)    ## Üstüne eklenen ışıma
@export var cool_time: float = 0.3           ## Açığın son bu kadarında soğur (sn)
@export var cool_floor: float = 0.4          ## Açığın son karesindeki kızıllık (tamının payı); sonra birden söner
@export var sparks: ParrySettings            ## Vuruşta fışkıran kıvılcım (yalnız kıvılcım sayıları okunur)
