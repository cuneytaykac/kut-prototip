class_name EmberRules
extends Resource
## Köz (data/objects/ember.tres): yerde yanan küçük ateş, can verir. Sayılar tasarim.md'den ("2 can verir, sonra söner; koşuda 1–2 tane").

@export var heal: int = 2                    ## Verdiği can
@export var max_per_run: int = 2             ## Bir koşuda odalardan en çok bu kadar köz yanık gelir; fazlası sönük (Ember.always_lit olanlar sayılmaz)
@export var reach: Vector2 = Vector2(22, 20) ## Dokunma alanı: eni ve boyu, ayağı düğümün yerinde

@export_group("Görünüş (yer tutucu, kodla)")
@export var bed: float = 14.0                ## Kor yatağının eni
@export var flame_height: Vector2 = Vector2(7, 12)   ## Alevin en kısa ve en uzun boyu
@export var flicker: float = 0.11            ## Bir titreme (sn)
@export var coal_color: Color = Color(0.2, 0.12, 0.1)
@export var ember_color: Color = Color(0.95, 0.36, 0.1)
@export var flame_color: Color = Color(1.0, 0.62, 0.16)
@export var core_color: Color = Color(1.0, 0.92, 0.6)
@export var halo: float = 0.16               ## Çevresindeki sıcak ışığın koyuluğu
@export var die_time: float = 0.5            ## Can verince bu sürede söner
@export var smoke_time: float = 1.6          ## Sönünce duman bu kadar tüter
@export var smoke_color: Color = Color(0.75, 0.72, 0.68, 0.5)
