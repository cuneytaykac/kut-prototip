class_name BackdropLayer
extends Resource
## Arka planın (ya da ön otun) bir katı: resmi, yeri, hızı, sırası. Resim değişince yalnız bu veri değişir.

@export var texture: Texture2D
@export var pixels_per_unit: float = 4.0     ## Resmin çözünürlüğü: 1 birim = 1080p'de 4 piksel
@export var spot: Vector2 = Vector2.ZERO     ## Sol üst köşenin ekrandaki yeri (birim); kamera odanın sol altındayken
@export var follow: float = 0.0              ## Kayma oranı. 0: ekranda sabit (gök), 1: odayla birlikte, 1'den büyük: önde
@export var sink: float = -1.0                ## Yüksek odada kamera yükseldikçe aşağı kayma oranı; -1: follow kadar
@export var deepens: bool = false            ## Yüksek odada altı boş kalmasın diye ters çevrilmiş eşi altına eklenir
@export var drift: float = 0.0               ## Kendi kendine sağa kayma (birim/sn)
@export var breath: float = 0.0              ## Bir sönüp yanmanın süresi (sn); 0: sabit
@export var breath_low: float = 0.0          ## Dinlenirken opaklık
@export var breath_high: float = 1.0         ## Kabarınca opaklık; düşükse kat o anda söner
@export var material: Material               ## Rüzgâr gibi gölgelendirici; boş kalabilir
@export var repeats: bool = true             ## Yana döner; resmin iki kenarı birbirini tutmalı
@export var order: int = -8                  ## Çizim sırası. Zemin -3, karakterler -2..0, ön ot 1 ve üstü


func size() -> Vector2:
	return texture.get_size() / pixels_per_unit
