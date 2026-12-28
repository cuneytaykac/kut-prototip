class_name AldaciStats
extends EnemyStats
## Aldaçı'nın (Kül Bozkırı'nın boss'u) bütün sayıları: data/bosses/aldaci.tres. Kutu gövdeyle deneme: geniş savuruş, yükseliş, alçakta süzülme,
## dalış, perde, vurulan açık kanat, kanat kırılması. Tarif: bolum_bitirme/aldaci_dovus_2.md ("Kodlama için" tablosu, 1b dilimi). Can (900) EnemyStats.max_hp'de.

@export_group("Kim")
@export var body_size: Vector2 = Vector2(24, 60)
@export var walk_speed: float = 70.0             ## Yerde oyuncuya süzülür (birim/sn)
@export var damage: int = 1
@export var wake_size: Vector2 = Vector2(820, 300)   ## Oyuncu bu alana girince uyanır (kendi ortasına göre); bir kez görünce bırakmaz
@export var first_wait: float = 0.6              ## Uyanınca ilk hamleden önce
@export var move_gap: float = 0.8                ## İki hamle arası (yerde)

@export_group("Geniş savuruş")
@export var sweep_trigger: float = 70.0          ## Oyuncu bundan yakınsa savurur
@export var sweep_pull: float = 0.5              ## Geri çeker
@export var sweep_hold: float = 0.2              ## Donar: uyarı, yönü kilitlenir
@export var sweep_active: float = 0.12
@export var sweep_open: float = 1.2              ## Sonra açık
@export var sweep_parried_open: float = 1.6      ## Q'lanırsa
@export var sweep_reach: Vector2 = Vector2(100, 60)  ## Önde bu kadar (zincirin boyu), yerden bu kadar (50'de 48 zıplayan oyuncu 2 birimle kurtuluyordu)

@export_group("Havaya çıkış")
@export_range(0.0, 1.0) var phase2_share: float = 0.5   ## Canı bunun altına inince yükselir
@export var rise_time: float = 1.0               ## Yükseliş; kimseye vurmaz
@export var hover_height: float = 96.0           ## Dalıştan önce ayağı yerden bu kadar yukarı çıkar
@export var glide_height: float = 72.0           ## Saldırıları arasında alçakta süzülür: ayağı bu kadar yukarıda (zıplayanın kılıcı yetişir)
@export var glide_gap: float = 56.0              ## Alçakta süzülürken oyuncunun bu kadar yanına gelir
@export_range(0.1, 1.0) var aim_climb_share: float = 0.8   ## Dalış hazırlığının (dive_aim) bu payında yeniden hover_height'a çıkar
@export var return_time: float = 0.7             ## Saplandığı ya da düştüğü yerden yeniden yükselişi

@export_group("Dalış")
@export var dive_gap: float = 1.9                ## Saplı kalışın bitişinden yeni dalış hazırlığına: 0,7 yükseliş + 1,2 alçakta süzülme; ilk yükselişten sonra da bu kadar süzülür
@export var dive_aim: float = 0.6                ## Oyuncuya göre yerini alır
@export var dive_lock: float = 0.3               ## Donar: uyarı, kanat kapanır, yönü kilitlenir
@export var dive_run: float = 96.0               ## Oyuncunun bu kadar yanında durur (yerdeki oyuncuya 45 derece)
@export var dive_speed: float = 480.0
@export var dive_reach: float = 420.0            ## En çok bu kadar uçar; bir yere çarpmadıysa düşer
@export var min_drop: float = 32.0               ## Hedef, durduğu yükseklikten en az bu kadar aşağıdadır: zıplayana yatay dalmaz
@export var hover_speed: float = 90.0            ## Alçakta süzülürken (kovalayan yetişir)
@export var aim_speed: float = 320.0             ## Yerini alırken en çok
@export var slide_distance: float = 60.0         ## Yere vurunca kayar
@export var slide_time: float = 0.3
@export var ram_speed: float = 60.0              ## Kayarken bundan hızlıysa çarptığını kırar, değdiğine vurur
@export var strike_size: Vector2 = Vector2(28, 52)   ## Dalarken ve kayarken vuran gövde
@export var strike_lead: float = 16.0            ## Vuran gövdesi hedefe bu kadar kala oyuncuya değer (ölçüldü): isabete kalan süre buna göre söylenir
@export var stuck_time: float = 1.4              ## Yere saplı: açık
@export var buried_time: float = 2.4             ## Çatlak perdeyi yıktı, taşların altında: açık
@export var dive_parried_open: float = 1.8       ## Dalışı Q'lanırsa olduğu yere düşer
@export var dive_miss: float = 36.0              ## Hedefe bundan uzakta bir duvara çarpacaksa dalmaz: yere iner, yürüyüp savurur
@export var ground_chase_time: float = 2.5       ## Havadan inince en çok bu kadar yürür, yetişemezse yeniden havalanır
@export var bury_pull: float = 12.0              ## Perdeyi yıkınca yerine bu çabuklukla yığılır (1/sn)

@export_group("Havada vurulma")
@export var air_hits_to_fall: int = 3            ## Havadayken bu kadar isabet düşürür
@export var knock_open: float = 2.0

@export_group("Kanat (yalnız havada vurulur)")
@export var wing_reach: float = 90.0             ## Açık kanat gövdenin iki yanına bu kadar uzanır (açıklık 180)
@export var wing_below: float = 24.0             ## Kanadın alt kenarı ayağından bu kadar aşağıda
@export var wing_above: float = 10.0             ## Üst kenarı ayağından bu kadar yukarıda
@export var wing_break_hits: int = 6             ## Havada toplam bu kadar isabet kanadı kırar (air_hits_to_fall'da düşer)
@export var wing_break_open: float = 3.0         ## Kanat kırılınca açık; sonra 3. aşama (uçamaz)
@export_range(0.0, 1.0) var phase3_share: float = 0.25   ## Kıramayan takılmasın: can bunun altına inince kanat kendiliğinden kırılır

@export_group("Kutu görünüş (yer tutucu)")
@export var body_color: Color = Color(0.2, 0.19, 0.26)
@export var open_color: Color = Color(0.42, 0.36, 0.4)      ## Açıkken
@export var stick_color: Color = Color(0.74, 0.7, 0.64)
@export var warn_color: Color = Color(0.15, 0.745, 0.77)    ## Uyarı (turkuaz, oyunun uyarı rengi): donduğu an çubuk ve göz parlar
@export var wing_color: Color = Color(0.36, 0.34, 0.37, 0.8)    ## Açık kanat: koyu kül
@export var wing_tip_color: Color = Color(0.95, 0.47, 0.16)    ## Tüy uçlarının koru
@export var mark_color: Color = Color(1.0, 0.93, 0.62)      ## Can çizgisinin üstündeki isabet işaretleri
@export var eye_color: Color = Color(0.95, 0.9, 0.78)
@export var stick_length: float = 46.0
@export var aim_line_alpha: float = 0.35         ## Donarken dalışın hattı bu kadar görünür (0: yok)
