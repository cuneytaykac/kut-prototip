class_name StepSet
extends Resource
## Bir adım sesi takımı (data/steps/*.tres): toprakta ve tahtada çalan sesler

@export var title: String = ""
@export var earth: Array[AudioStream] = []
@export var wood: Array[AudioStream] = []    ## Boşsa tahtada da toprağınki çalar
@export var by_foot: bool = false            ## Eski kural: 1. ve 3. ses bir ayağın, 2. ve 4. ötekinin; yineleyebilir, kısılmaz
