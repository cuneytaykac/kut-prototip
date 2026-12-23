class_name ChainRules
extends Resource
## Kombo zincirinin sayıları (PlayerChain; data/player_chain.tres). Üç kural birlikte açılır kapanır.

@export var enabled: bool = true             ## Kapalı: eski hâl, dash ve parry kombonun sırasını siler
@export var link_time: float = 0.25          ## Dash ya da parry bittikten sonra sıradaki vuruşun çıkabildiği süre (sn)
@export var lunge_distance: float = 20.0     ## Dash'ten çıkan vuruş ne kadar daha sokulur (birim); en çok
@export var lunge_time: float = 0.034       ## Sokulma bu sürede biter (sn): dash'in devamı gibi, vuruş duruşunda ayak kaymaz
@export var late_time: float = 0.14          ## Dash bittikten sonra bu süre içinde basılan vuruş da sokulur; yalnız önünde erişilecek düşman varsa (sn)
@export var enemy_gap: float = 17.0          ## Sokulurken önündeki düşmanın kenarına en çok bu kadar yaklaşır (oyuncunun ortasından)
@export var dash_memory: float = 0.20        ## Dash basışı bu kadar hatırlanır (sn)
