class_name GuardRules
extends Resource
## Savunan Körmös (24 Aralık: kalıcı; data/enemies/kormos_guard.tres): omuz demiri sağlamken duruş alır, duruşta önden gelen vuruşu geri çevirir,
## ardından karşılık baltası indirir. Süre saniye, uzaklık birim. Kararı KormosGuard verir.

@export var is_on: bool = false              ## Kapalı (25 Aralık, kullanıcı: "şimdilik kaldır, ileride bakarız"): işaretli dalgada (FightWave.guards) savunan gelmez. Açmak için true; kullanıcı açana kadar dokunulmaz

@export_group("Kim")
@export var hp_share: float = 1.43           ## Canı ötekilerin bu katı (42 → 60)
@export var irons: int = 1                   ## Omuz demiri; bitince savunma o dövüşte biter

@export_group("Duruş")
@export var form_time: float = 0.1           ## Kurulması; bu sırada vurulursa bozulur
@export var stance_time: float = 1.2         ## Kurulduktan sonra en çok bu kadar sürer
@export var near: float = 110.0              ## Oyuncu yatayda bundan yakınsa
@export var level: float = 24.0              ## ve yükseklik farkı bundan azsa
@export var quiet_time: float = 0.4          ## ve bu kadardır vurulmadıysa duruş alır

@export_group("Sekme")
@export var wait: float = 0.12               ## Geri çevrilen oyuncunun yeni vuruşu bu kadar bekler; dash ve parry beklemez
@export var answer_time: float = 0.5         ## Karşılık baltası sekmeden bu kadar sonra iner
@export var held_answer_time: float = 0.65   ## Sekme anında vuruş tuşu basılıysa: ağır vuruş yetişsin
@export var recoil_frames: int = 3           ## Çırağın vuruş karesi bu kadar kare geri oynar (yalnız görüntü)
@export var hitstop: float = 0.04
@export var spark: ParrySettings             ## Sekmenin kıvılcımı; boşsa yok

@export_group("Demir kırılınca")
@export var open_time: float = 1.9           ## Açık kaldığı süre
@export var open_feel: ParrySettings         ## Açıkken yediği vuruşun itişi ve tozu (parry sersemliğiyle aynı)

@export_group("Görünüş")
@export var size: float = 1.1                ## Boyu (yalnız resim; vuruş kutusu aynı)
@export var pose: PackedScene                ## Savunma duruşu, katman katman (scenes/kormos_guard_pose.tscn); parça ayrı: Iron (taş), IronGlow (kor), altında IronOld
@export var cool_time: float = 0.5           ## Kırılınca korun sönme süresi
@export var shard_radius: float = 4.0        ## Kırılan kıymıkların dağıldığı yarıçap (birim)

@export_group("Dağ parçası")
@export var piece_on: bool = false           ## Omuzdaki dağ parçası görünsün (kullanıcı 25 Aralık'ta görünüşü reddetti: kapalı). Kapalıyken katman, kor ve düşen yarı yok; savunan sıradan Körmös'ün omuz demiriyle görünür
@export var piece: GuardPiece                ## Kliplerde parçanın katmanları (data/enemies/kormos_guard_piece.tres)
@export var piece_shader: Shader             ## Taşın ve korun boyası
@export var pose_spot: Vector2 = Vector2(45, -248)   ## Pozda parçanın ortası, resim pikseli (ayağa göre; sola bakarken)
@export var glow_low: float = 0.85           ## Kor solurken en sönük hâli (1: tam)
@export var glow_period: float = 1.6         ## Bir soluk (sn)
@export var glow_bump: float = 0.25          ## Sekmede kor bu kadar tam yanar (sn)

@export_group("Kırılan parça")
@export var half_stones: Array[Texture2D] = []         ## İki yarı: sol (yüz yanı), sağ (sırt yanı)
@export var half_glows: Array[Texture2D] = []
@export var half_starts: PackedVector2Array = [Vector2(-13, -20), Vector2(26, -17)]        ## Çıkış yeri, parça ortasına göre (resim pikseli, sola bakarken)
@export var half_laid_starts: PackedVector2Array = [Vector2(20, -13), Vector2(17, 26)]     ## Parça geriye yatıkken (yarılar 90° dönük başlar)
@export var half_speeds: PackedVector2Array = [Vector2(14, 80), Vector2(62, 46)]          ## İlk hız (birim/sn): x vuruşun yönüne, y yukarı. Yüz yanındaki dik çıkar: yüzün önüne düşmez
@export var half_spins: PackedFloat32Array = [-4.0, 6.5]   ## Dönüş (radyan/sn)
@export var half_gravity: float = 760.0
@export var half_rest: float = 2.5           ## Yarılar bu kadar görünür (sn), sonra solar
@export var half_fade: float = 0.6

@export_group("Ses")
@export var bounce_sounds: Array[AudioStream] = []
@export var bounce_pitch: float = 0.82       ## Biraz kalın
@export var bounce_db: float = 0.0
@export var break_sounds: Array[AudioStream] = []
@export var break_db: float = 0.0
