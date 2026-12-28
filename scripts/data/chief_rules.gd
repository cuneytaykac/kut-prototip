class_name ChiefRules
extends Resource
## Baş Körmös (elit, kredisiz deneme; data/enemies/kormos_chief.tres): tek hamlede iki balta, iki omuz demiri. Süre saniye, uzaklık birim.
## Kararı KormosChief verir; demirin görünüşü ve sesi ChiefIrons'ta. Canı FightPower.chief_hp'dedir (güce göre değişir).
## Savunma duruşu yoktur: kılıç ondan hiç sekmez.

@export_group("Kim")
@export var size: float = 1.25               ## Resmin boyu (eldeki Körmös klipleri büyütülür: YER TUTUCU görünüş)
@export var body_size: Vector2 = Vector2(22, 48)
@export var hurt_size: Vector2 = Vector2(26, 48)
@export var walk_speed: float = 55.0
@export var bare_walk_speed: float = 80.0    ## İki demir gidince
@export var knockback_share: float = 0.3     ## Vuruşun itişinin bu kadarı işler: ağırdır, hazırlığı kesilmez
@export var step_off_pace: float = 90.0      ## Diz boyu basamaktan inerken en az bu hızla kopar: geniş gövdesi kenara takılmasın

@export_group("İki balta")
@export var first_raise: float = 0.65        ## 1. balta: kaldırır
@export var bare_first_raise: float = 0.5    ## İki demir gidince 1. baltayı daha çabuk kaldırır (hazırlık 0,80 → 0,65)
@export var second_raise: float = 0.45       ## 2. balta: kaldırırken oyuncuya döner ve ilerler
@export var hold: float = 0.15               ## Donar: yönü burada kilitlenir
@export var active: float = 0.1              ## İsabet
@export var stuck: float = 0.9               ## 2. baltadan sonra balta saplı
@export var pull: float = 0.2                ## Söker
@export var reach: Vector2 = Vector2(50, 56) ## Baltanın alanı: önde, yerden yukarı
@export var trigger_range: float = 42.0      ## Oyuncu bundan yakınsa hamleye başlar
@export var second_step: float = 40.0        ## 2. baltayı kaldırırken ilerlediği yol
@export var step_stop: float = 26.0          ## Oyuncuya bundan yakınken ilerlemez: içinden geçmesin
@export_range(0.0, 1.0) var second_pull_share: float = 0.35  ## 2. kaldırışın bu payında balta yerden sökülür (söküş kareleri), kalanında kalkar

@export_group("Omuz demiri")
@export var irons: int = 2
@export_range(0.0, 1.0) var iron_share: float = 0.5   ## Demir dururken kombo ve havada vuruş bu kadar hasar verir
@export var tear_stagger: float = 0.9        ## Demiri kopunca sersemliği
@export var heat_time: float = 1.2           ## 2. baltası karşılanınca açık kaldığı ve demirin kızgın kaldığı süre
@export var open_feel: ParrySettings         ## Açıkken yediği vuruşun itişi ve tozu
@export var shard_range: float = 70.0        ## Kopan demir uçtuğu yanda bu kadar yakındakine çarpar
@export var shard_damage: int = 1            ## Çarptığına verdiği hasar (FightPower on katıyla sayar: 10)
@export var shard_knockback: float = 160.0   ## Sıradan Körmös'ü sersemletir (KormosStats.stagger_knockback 150)
@export var shard_slack: float = 6.0         ## Öbür yanda bu kadar yakındaki de sayılır

@export_group("Demirin görünüşü (yer tutucu, kodla)")
@export var shoulders: GuardPiece            ## Her klipte omuzun yeri (eldeki ölçü; yalnız noktaları kullanılır)
@export var rest_spot: Vector2 = Vector2(60, -254)   ## Ölçü yoksa omuz: resim pikseli, ayağa göre, sola bakarken
@export var plate_size: Vector2 = Vector2(11, 6)     ## Öndeki levha (birim)
@export var back_size: Vector2 = Vector2(8, 5)       ## Arkadaki levha
@export var back_offset: Vector2 = Vector2(7, -1)    ## Arkadaki levhanın yeri: sırta doğru, yukarı
@export var iron_color: Color = Color(0.25, 0.26, 0.31)
@export var iron_edge: Color = Color(0.62, 0.62, 0.66)
@export var hot_color: Color = Color(1.0, 0.47, 0.1)
@export var hot_core: Color = Color(1.0, 0.9, 0.62)
@export var hot_pulse: float = 0.18          ## Kızgın demirin bir yanıp sönmesi (sn)
@export var ring_flash: float = 0.1          ## Demire vurulunca kenarı bu kadar parlar (sn)
@export var ring_spark: ParrySettings        ## Demire vuruşun kıvılcımı
@export var shard_radius: float = 4.0        ## Koparken saçılan kıymıkların yarıçapı
@export var piece_speed: Vector2 = Vector2(125, 150)  ## Kopan levhanın hızı: vuruşun yönüne, yukarı
@export var piece_gravity: float = 760.0
@export var piece_spin: float = 11.0         ## Radyan/sn
@export var piece_cool: float = 0.7          ## Kopan levha bu sürede soğur
@export var piece_rest: float = 2.5          ## Yerde bu kadar durur, sonra solar
@export var piece_fade: float = 0.6

@export_group("Ses")
@export var ring_sounds: Array[AudioStream] = []   ## Demire vuruş
@export var ring_pitch: float = 1.12
@export var ring_db: float = -3.0
@export var tear_sounds: Array[AudioStream] = []   ## Demir kopar
@export var tear_db: float = 0.0
@export var heat_sounds: Array[AudioStream] = []   ## 2. balta karşılandı, demir kızardı (boşsa yalnız parry'nin sesi)
@export var heat_db: float = -4.0
