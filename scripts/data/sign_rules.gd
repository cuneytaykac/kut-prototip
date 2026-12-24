class_name SignRules
extends Resource
## Öğreten tuş işaretleri (KeySigns; data/key_signs.tres). Süre saniye, uzaklık birim.

@export_group("Taş")
@export var stone_place: Vector2 = Vector2(0, -56)    ## Levhanın alt ortası, taşın ayağına göre
@export var quiet_range: float = 130.0                ## Bu kadar yakında düşman varken taşınki çıkmaz

@export_group("Q")
@export var bright: float = 0.4                       ## İsabete bu kadar kala parlar
@export var place: Vector2 = Vector2(0, -46)          ## Oyuncunun ayağına göre: başının üstü
@export var level: float = 40.0                       ## Oyuncudan bu kadar yukarıda ya da aşağıda olanın baltası ve koşusu sayılmaz
@export var charge_lessons: int = 1                   ## Domuzun koşusu bu kadar kez karşılanana dek
@export var arrow_lessons: int = 1                    ## Ok bu kadar kez karşılanana dek

@export_group("Q: balta")
@export var axe_near: float = 60.0
@export var axe_lessons: int = 3                      ## Bu kadar olağan balta karşılanana dek çıkar
@export var answer_lessons: int = 2                   ## Bu kadar karşılık baltası (Sert düşman) karşılanana dek; küçülmez
@export var shrink: float = 0.15                      ## Olağan baltada, her karşılamada bu kadar küçülür (pay)
@export var fade: float = 0.25                        ## ve bu kadar silikleşir

@export_group("Renk")
@export var light: Color = Color(1.0, 0.925, 0.77)
@export var dim: Color = Color(0.24, 0.2, 0.19)
@export var dark: Color = Color(0.12, 0.08, 0.06)
@export var glow: Color = Color(1.0, 0.77, 0.38)
