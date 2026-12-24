class_name ShoulderRules
extends Resource
## Omuz mesafesi (data/enemies/kormos_shoulder.tres): iç içe giren iki Körmös'ten biri yana kayar, baltalar üst üste inmez.
## Uzaklık birim, hız birim/sn.

@export var is_on: bool = true               ## false: 24 Aralık öncesi, Körmös'ler iç içe girer
@export var gap: float = 18.0                ## İki Körmös yatayda bundan yakınsa biri kayar
@export var level: float = 20.0              ## Yükseklik farkı bundan azsa: basamağın üstündeki, alttakini itmez
@export var speed: float = 120.0             ## Kayma hızı
@export var swing_reach: float = 34.0        ## Baltası kalkmış olan, oyuncuya bundan uzaksa kaymaz: baltası boşa inmesin
@export var steps: bool = false              ## Kayarken yürüyüş kareleri oynar (balta kalkmamışken); false: durduğu karede kayar
