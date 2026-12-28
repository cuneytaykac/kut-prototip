class_name ArcherAimSprites
extends AimFigure
## Yeni Okçu'nun nişan karesi: açı başına önceden çizilmiş tek bir sayfa (assets/character/okcu_yeni/aim.png). Döndürme yok:
## açı en yakın on üç değerden birine oturur (−60 … +60, 10'ar), o açının satırından kare alınır. Sütun atış karesidir.
## Eski AimFigure'ın katmanları bu düğümde kullanılmaz; yalnız arms (tek sayfa) ve göz ışığı görünür. Göz ışığının yeri
## pose.eye'dadır: sıra açı satırıdır (eskisinde kare sırasıydı).

const STEP_DEG := 10.0       ## Açı adımı: sayfadaki satırlar bu aralıkla
const ROWS := 13             ## −60 … +60
const COLUMNS := 9           ## Nişanın kapsadığı atış karesi sayısı


func _ready() -> void:
	legs.visible = false
	belly.visible = false
	arms.hframes = COLUMNS
	arms.vframes = ROWS


## time kullanılmaz: açı klipten bağımsız, kare yalnız sütunu seçer
func show_frame(frame: int, _time: float, angle: float) -> void:
	var column := clampi(frame - pose.first_frame, 0, COLUMNS - 1)
	var row := clampi(roundi(rad_to_deg(angle) / STEP_DEG) + 6, 0, ROWS - 1)
	arms.frame = row * COLUMNS + column
	eye.position = pose.eye[row]
