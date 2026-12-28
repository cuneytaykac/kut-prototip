class_name RunRoom
extends Resource
## Koşunun bir odası: hangi LDtk odası, durağında kaçıncı sırada gelir, zincirde ne işe yarar.
## Giriş ve çıkış odanın kendi dosyasındadır (PlayerStart solda, Exit sağda).
## Dövüş ve görünüş burada verilirse odayla birlikte gelir; verilmezse deneme sahnesindekiler geçerlidir (SteppeTrial.fights, room_looks).
## Oyuncu odanın durağını ilk kez geçene dek (RunChain.teaches) odanın dövüşü first_fight'tır; sonra her zamanki dövüş geri gelir.

enum Kind { FIGHT, HEARTH, BOSS }

@export var level: String = ""               ## LDtk oda adı
@export var kind: Kind = Kind.FIGHT
@export var slot: int = 1                    ## Durağındaki sırası. Aynı sırayı paylaşan odalardan koşuya biri gelir; sırada tekse her koşuda gelir
@export var tier: int = 1                    ## Zorluk (1-5): bilgi içindir, dizilişi sıra belirler
@export var teaches: bool = false            ## Öğretme odası: durağı ilk kez geçilene dek sırasından zar atılmaz, bu oda gelir
@export var ember: bool = false              ## Odada köz var (LDtk'de Ember). Bilgidir: koşuda kaçının yanık geleceğini köz kendi sayar (EmberRules.max_per_run)
@export var fight: RoomFightPlan
@export var first_fight: RoomFightPlan       ## Tanıtım dövüşü: her durak tek yeni şey tanıtır; durak ilk kez geçilene dek gelir. Boşsa hep `fight` gelir
@export var perches: PackedVector2Array = [] ## Dar tünekler: burada duran ya da buraya inen tanıtılmamış türün yerine düz düşman konmaz, o düşman atlanır
@export var perch_moves: PackedVector2Array = []   ## Çift çift (tünek, yeni yer): o tünekteki tanıtılmamış türün yerine gelen düz düşman tünekte değil yeni yerde durur
@export var look: RoomLook                   ## Boşsa oda gri kutularla çizilir
@export var caption: String = ""             ## Odanın ortasında yazar: yer tutucu odalar için
