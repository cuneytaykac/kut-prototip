class_name GuardRules
extends Resource
## Savunan Körmös (deneme, 0 tuşu; data/enemies/kormos_guard.tres): omuz demiri sağlamken duruş alır, duruşta önden gelen vuruşu geri çevirir,
## ardından karşılık baltası indirir. Süre saniye, uzaklık birim. Kararı KormosGuard verir.

@export var is_on: bool = false              ## Deneme tuşu açıp kapatır; sıradaki dalgadan geçerli. Açılışta kapalı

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
@export var pose: PackedScene                ## Savunma duruşu, katman katman (scenes/kormos_guard_pose.tscn); omuz demiri ayrı katman: Iron
@export var plate_shader: Shader             ## Pozdaki omuz demirinin boyası
@export var plate_heat: float = 0.65         ## Kızgın demirin ısısı (Kül Domuzu hesabı: 0,65 turuncu)
@export var plate_spot: Vector2 = Vector2(44, -233)   ## Pozda demirin ortası, resim pikseli (ayağa göre; sola bakarken)
@export var iron_shader: Shader              ## Öteki resimlerde demir ayrı katman değil: gövde resminde omuzun çevresini kızdırır
@export var iron_spot: Vector2 = Vector2(64, -246)   ## Öteki resimlerde omuzun yeri, resim pikseli (ayağa göre; sola bakarken)
@export var iron_radius: float = 44.0        ## Resim pikseli
@export var iron_color: Color = Color(1.0, 0.5, 0.1)
@export var iron_dark: float = 0.42          ## Bundan açık pikseller (ten) boyanmaz
@export var cool_time: float = 0.5           ## Kırılınca sönme süresi
@export var shard_radius: float = 4.0        ## Kırılan parçaların dağıldığı yarıçap (birim)

@export_group("Ses")
@export var bounce_sounds: Array[AudioStream] = []
@export var bounce_pitch: float = 0.82       ## Biraz kalın
@export var bounce_db: float = 0.0
@export var break_sounds: Array[AudioStream] = []
@export var break_db: float = 0.0
