extends "res://tools/check_health.gd"
## Baltalı kaç vuruşta, kaç saniyede ölüyor, pencere açmaz: ana oyunda gerçek oyuncu, tek düşman, ölene dek kombo.
## Üç sütun: eski baltalı 65, yeni baltalı 42, yeni baltalı 65; ustalıksız ve ustalıklı; saldırmayan ve saldıran düşman.
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır.
## godot --headless --fixed-fps 60 --path . res://tools/measure_gecis_vurus.tscn
## Satır: "VURUS sutun ustalik kip hasarli_vurus sekme sure(sn) (seed başına)"

const NEW_AXE := "res://scenes/kormos_yeni.tscn"
const SEEDS := 9
## [ad, sahne, "Yeni" can mı]
const COLUMNS := [["eski65", KORMOS_SCENE, true], ["yeni42", NEW_AXE, false], ["yeni65", NEW_AXE, true]]


func _run() -> void:
	seed(7)
	late.process_priority = 1000
	late.process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(late)
	reparent(get_tree().root)
	get_tree().current_scene = null
	await _enter_from_menu("giris")
	for level: int in 2:
		for calm: bool in [true, false]:
			for column: Array in COLUMNS:
				var hits: Array[int] = []
				var turned: Array[int] = []
				var times: Array[float] = []
				var alive := 0
				for i in SEEDS:
					seed(100 + i)
					world.is_sturdy = column[2]
					world.power_index = level
					var bounced := [0]
					var count := func(_hit: HitData) -> void: bounced[0] += 1
					player.combat.hit_turned.connect(count)
					var result: Array = await _duel(column[1], calm)
					player.combat.hit_turned.disconnect(count)
					var drops := result[0] as Array
					hits.append(drops.size())
					turned.append(bounced[0])
					times.append(result[2])
					if i == 0:
						print("DOKUM %s %d %s hasar %s" % [column[0], level, "sakin" if calm else "saldiran", drops])
					if result[2] >= 14.9:
						alive += 1
				print("VURUS %s %s %s vurus %s sekme %s sure %s olmeyen %d" % [column[0], "ustalikli" if level else "ustaliksiz", "sakin" if calm else "saldiran",
						_middle(hits), _middle(turned), "%.1f" % _middle(times), alive])
	print("SONUC: olcum bitti, hata %d %s" % [errors.total, errors.first])
	get_tree().quit()


## Ortanca
func _middle(values: Array) -> float:
	var sorted := values.duplicate()
	sorted.sort()
	return float(sorted[sorted.size() / 2])
