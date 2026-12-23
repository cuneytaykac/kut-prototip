class_name DamgaEffect
extends Node
## Takılı bir Damga'nın etkisi. DamgaSlots kurar ve yuvadaki hareketi haber verir; oyuncunun kodu bunu bilmez.

var player: Player
var damga: Damga


## Hareket başladı. at: başladığı yer (oyuncunun ayağı)
func move_began(_at: Vector2) -> void:
	pass


## Hareket sürüyor: bu fizik karesinde gidilen yol
func move_ran(_from: Vector2, _to: Vector2) -> void:
	pass


func move_ended() -> void:
	pass


## Kılıç yuvalarında: savuruş çıktı, vuruş alanı açıldı. İsabetten önce gelir
func move_struck() -> void:
	pass


## Kılıç yuvalarında: savuruş birini buldu; hasarı işlendi, belki öldü
func move_hit(_target: Hurtbox) -> void:
	pass


## Damga çıkarılıyor ya da oda değişti: dünyada bıraktıklarını toplar
func clear() -> void:
	pass


## Yuvadan çıktı; clear'dan sonra, silinmeden önce
func removed() -> void:
	pass
