class_name AwarenessSettings
extends Resource
## Düşmanın farkındalığı: görüş, duyma, haber, unutma, devriye (EnemyAwareness). Uzaklık birim, süre saniye, açı derece.
## EnemyStats.awareness boşsa hiçbiri yoktur: düşman, görüş alanına gireni duvarın ardından da bilir (ana oyun).

@export_group("Görüş ve duyma")
@export var sight_range: float = 190.0        ## Baktığı yönde
@export var sight_angle: float = 50.0         ## Yatayın bu kadar üstünü ve altını
@export var keep_share: float = 1.25          ## Fark ettikten sonra yön aranmaz, uzaklık bu katına çıkar: içinden dash atan arkada kaybolmasın
@export var hearing: float = 65.0             ## Çevresinde, arkası dahil. Duvar bunu da keser
@export var eye_height: float = 30.0          ## Işın buradan çıkar; nişan alan Okçu'nunki okun yolundan (ArcherAim)

@export_group("Fark etme")
@export var notice_time: float = 0.3          ## Durur, döner, irkilir. 0: beklemeden saldırır (Okçu)
@export var startle_height: float = 2.0       ## Gövdesi bu kadar kalkıp oturur
@export var call_range: float = 120.0         ## Arada engel yoksa bu uzaklıktaki arkadaşını uyandırır
@export var call_delay: Vector2 = Vector2(0.2, 0.4)

@export_group("Unutma")
@export var lose_time: float = 2.5            ## Bu kadar göremezse son gördüğü yere gider
@export var search_speed: float = 45.0
@export var look_time: float = 0.5            ## Orada iki yana da bu kadar bakar, sonra yerine döner

@export_group("Devriye")
@export var patrol_speed: float = 28.0
@export var patrol_reach: float = 40.0        ## Yerinin iki yanına
@export var rest: Vector2 = Vector2(0.6, 1.2) ## Uçta durur, sonra döner
@export_range(0.0, 1.0) var walk_share: float = 1.0 ## Döndükten sonra yürüme olasılığı; yürümezse yalnız bakar
@export var leg: float = 0.0                  ## Bir seferde yürüdüğü; 0: uca kadar
@export var edge_gap: float = 18.0            ## Ortası kenara bundan çok yaklaşmaz
@export var friend_gap: float = 34.0          ## Önünde bu kadar yakında arkadaşı varsa döner: üst üste yürümezler

@export_group("Oyuncu başka yükseklikteyken")
@export var above: float = 0.0                ## Ayağı bundan yüksekte olan oyuncuya yetişemez: altında gezinir. 0: kapalı
@export var below: float = 0.0                ## Alçakta olana. 0: kapalı
@export var pace_reach: float = 50.0          ## Oyuncunun iki yanına
@export var pace_speed: float = 45.0
@export var pace_rest: Vector2 = Vector2(0.4, 0.8)
