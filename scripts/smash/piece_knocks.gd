class_name PieceKnocks
extends Node
## Kırılan eşyanın yere düşen parçaları duyulur. Kırılma ânında en iri birkaçı seçilir; her biri yere ilk değdiğinde bir kez,
## boyuna göre kısık çalar. Önceki sesin dibine düşen susar: üst üste binip patırtı olmasın.

const SLACK := 0.001                         ## Kare süresinin yuvarlaması

var _sounds: SmashSounds
var _pieces: SmashPieces
var _last: float = -INF                      ## Son çalanın ânı, parçaların saatiyle


func setup(sounds: SmashSounds, pieces: SmashPieces) -> void:
	_sounds = sounds
	_pieces = pieces
	pieces.touched_down.connect(_on_touched_down)


## flying: aynı kırılmanın parçaları. En çok most tanesi ses çıkarır; hepsi ufaksa yalnız en irisi, en kısık düzeyde
func choose(flying: Array[SmashPieces.Piece], sound: StringName, most: int) -> void:
	var loud := flying.filter(func(piece: SmashPieces.Piece) -> bool: return _sounds.rules.knock_level(piece.area()) > -INF)
	loud.sort_custom(func(a: SmashPieces.Piece, b: SmashPieces.Piece) -> bool: return a.area() > b.area())
	if loud.is_empty() and not flying.is_empty():
		loud.append(flying.reduce(func(a: SmashPieces.Piece, b: SmashPieces.Piece) -> SmashPieces.Piece: return a if a.area() >= b.area() else b))
	for piece: SmashPieces.Piece in loud.slice(0, most):
		piece.sound = sound


func _on_touched_down(piece: SmashPieces.Piece) -> void:
	if _pieces.clock - _last < _sounds.rules.knock_gap - SLACK:
		return
	_last = _pieces.clock
	_sounds.play(piece.sound, maxf(_sounds.rules.knock_level(piece.area()), _sounds.rules.knock_levels[-1]), piece.position)
