class_name DialogController
extends Node
## 4.10 — Events.dialog_requested'ı dinler, diyalogları sırayla gösterir (oyun durur).
## Her diyalog bitince Events.dialog_finished yayar.

var _queue: Array[DialogData] = []
var _layer: CanvasLayer


func _ready() -> void:
	Events.dialog_requested.connect(_on_requested)


func _on_requested(dialog: DialogData) -> void:
	if dialog == null or dialog.lines.is_empty():
		return
	_queue.append(dialog)
	if _layer == null:
		_show_next()


func _show_next() -> void:
	var dialog: DialogData = _queue.pop_front()
	_layer = CanvasLayer.new()
	_layer.layer = 7
	_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_layer)
	var box := DialogBox.new()
	box.dialog = dialog
	_layer.add_child(box)
	box.finished.connect(_on_finished.bind(dialog))
	get_tree().paused = true


func _on_finished(dialog: DialogData) -> void:
	_layer.queue_free()
	_layer = null
	if _queue.is_empty():
		get_tree().set_deferred("paused", false)  # kapatan tuş aynı karede oyunu etkilemesin
	Events.dialog_finished.emit(dialog)
	if not _queue.is_empty():
		_show_next()
