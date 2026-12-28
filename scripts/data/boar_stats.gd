class_name BoarStats
extends EnemyStats
## Kül Domuzu'nun dövüş sayıları (data/enemies/boar.tres). Kaynak: design/oynanis/tasarim.md, 8. bölüm.
## Süreler saniye, uzaklıklar birim; uzaklık domuzun ortasından ölçülür.

@export_group("Yürüyüş")
@export var walk_speed: float = 35.0             ## Yalnız geri geri: koşu mesafesi açar
@export var enter_speed: float = 170.0           ## Ekranın kenarından dalarken (EdgeEntrance)
@export var sight_range: float = 180.0
@export var attack_cooldown: float = 0.3         ## İki koşu arası. Tasarımda 0,7: tek açıkta ölüyordu
@export var retreat_range: float = 110.0         ## Beklerken oyuncu bundan yakınsa geri yürür

@export_group("Koşu")
@export var charge_range: float = 60.0           ## Oyuncu bundan yakınsa önce mesafe açmaya çalışır
@export var crowded_time: float = 0.0            ## Beklemesi bitince bu kadar daha geri yürür, sonra yakından da koşar. Tasarımda hiç koşmuyordu: dibine giren bedava vuruyordu
@export var paw_time: float = 0.55               ## Hazırlığın ilk bölümü: kafa yerde, iki kez eşeler; oyuncuya döner
@export var hold_time: float = 0.15              ## Hazırlığın sonu: donar, gözü yanar; yönü kilitlenir
@export var run_speed: float = 380.0
@export var run_time: float = 0.8                ## En uzun koşu. Tasarımda 0,6: eşelerken yürüyüp uzaklaşan hep kurtuluyordu
@export var overrun: float = 20.0                ## Oyuncunun bu kadar ötesinde durmaya başlar. Tasarımda 30: dash'ten sonra kombo sığmıyordu
@export var skid_time: float = 0.25              ## Toparlanmanın ilk bölümü: kayar
@export var pant_time: float = 1.1               ## Toparlanmanın sonu: soluklanır (açığı). Tasarımda 0,95
@export var crash_time: float = 1.6              ## Duvara çarparsa toparlanmanın tamamı
@export var ram_speed: float = 190.0             ## Koşunun sonunda kayarken bu hızın üstünde çarparsa da barikatı kırar (birim/sn)
@export var damage: int = 1
@export var hit_front: float = 24.0              ## Vuruş alanı: burnun ucuna kadar
@export var hit_back: float = 4.0                ## ve ortasının bu kadar gerisine; sağrısı çarpmaz
@export var hit_height: float = 26.0             ## Görünen boyundan (28) az: üstünden sıyıran zıplama haksız yere vurulmasın

@export_group("Demir yüzün kırılması")
@export var broken_bonus: int = 1                ## Demiri kırıkken yediği her vuruşa eklenir
@export var break_push: float = 12.0             ## Kırılınca geriye kayışı; demiri kırıkken karşılanırsa ParrySettings.push
@export var break_feel: ParrySettings            ## Kırılmanın sarsıntısı ve kıvılcımı (yalnız bunlar okunur; oyunu ayrıca dondurmaz)
@export var shard_range: float = 70.0            ## Parçalar bu uzaklıktaki öteki düşmanlara vurur
@export var shard_damage: int = 1
@export var shard_knockback: float = 240.0

@export_group("Vurulunca")
@export var light_push: float = 3.0              ## Kombo ve havada vuruş; hamle kesilmez
@export var crush_push: float = 8.0              ## Ağır vuruş ve yere çakış
@export var stagger_time: float = 0.4            ## Ağır vuruş ve yere çakışta sersemleme; koşarken olmaz
@export var push_friction: float = 480.0
@export var clash_gap: float = 34.0              ## Karşılanınca çırağın bu kadar önünde durur: burnu kılıcına değer
