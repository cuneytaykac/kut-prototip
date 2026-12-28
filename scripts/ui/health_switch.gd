class_name HealthSwitch
extends Label
## Düşman canı denemesi: C eski ve yeni canı değiştirir (SteppeTrial.sturdy_powers), oda baştan kurulur; tempo yazısının yanında yazar.
## Açılışta YENİ; seçim ölünce ve yeni koşuda da kalır. F9 alınmadı: oyun düzenleyicinin içinde açıldıysa F9 onu duraklatır.
## Karar verilince bu düğüm sahneden çıkar, seçilen sayılar asıl güç dosyalarına yazılır.

const KEY := KEY_C

static var _kept_old: bool = false           ## Seçim yeni koşunun sahnesinde de kalır

@export var trial: SteppeTrial


func _ready() -> void:
	trial.is_sturdy = not _kept_old          # deneme ilk odayı kendi _ready'sinde kurar: ondan önce
	trial.choice_changed.connect(_write)
	trial.ready.connect(_write)


func _write() -> void:
	text = "Can: %s  [C]" % ("Yeni" if trial.is_sturdy else "Eski")


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY:
		_swap.call_deferred()


func _swap() -> void:
	_kept_old = trial.is_sturdy
	trial.is_sturdy = not trial.is_sturdy
	trial.choice_changed.emit()
	trial.retry()
