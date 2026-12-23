class_name SwordMark
extends Node
## Takılı Damga'nın kılıçtaki izi: çekilmişken namluda akkor işaret, kındayken kının ağzında sızan kor.
## Kılıç katmanının kendi piksellerini boyar: her karede yerinde durur, önündeki kol onu örter.

const BLADE := &"blade"
const HILT := &"sword"
const ALONG := 0.3                           ## İşaretin namludaki yeri (0 dip, 1 uç)
const BEAT := 12.0                           ## Parıltı saniyede bu kadar tazelenir

@export var slots: DamgaSlots
@export var pose: SwordPose
@export var shader: Shader

var _materials: Dictionary[StringName, ShaderMaterial] = {}
var _time: float = 0.0
var _beat: int = -1


func _ready() -> void:
	slots.changed.connect(_refresh)
	set_process(false)


func _refresh() -> void:
	var visual := slots.player.visual
	if visual == null:
		return                               # kutu görünüşü: kılıç yok
	var list := slots.equipped()
	set_process(not list.is_empty())
	for layer: StringName in [BLADE, HILT]:
		var material: ShaderMaterial = null
		if not list.is_empty():
			material = ShaderMaterial.new()
			material.shader = shader
			material.set_shader_parameter(&"mark_color", list[0].mark_color)
			_materials[layer] = material
		visual.layer_node(layer).material = material
	visual.repaint()


func _process(delta: float) -> void:
	var visual := slots.player.visual
	_time += delta
	_place(visual, BLADE, pose.blade, ALONG)
	_place(visual, HILT, pose.hilt, 0.0)
	if int(_time * BEAT) != _beat:
		_beat = int(_time * BEAT)
		visual.repaint()


func _place(visual: PlayerVisual, layer: StringName, poses: Dictionary[StringName, PackedVector2Array], along: float) -> void:
	var material := _materials[layer]
	var node := visual.layer_node(layer)
	var ends := pose.segment(poses, visual.clip, visual.frame)
	material.set_shader_parameter(&"shown", not ends.is_empty())
	if ends.is_empty():
		return
	material.set_shader_parameter(&"region", node.region_rect.position)
	material.set_shader_parameter(&"at", ends[0].lerp(ends[1], along) - node.position)
	material.set_shader_parameter(&"direction", (ends[1] - ends[0]).normalized())
	material.set_shader_parameter(&"etched", layer == BLADE)
	var hot := 1.0 if slots.player.state == Player.State.DASH else 0.82 + 0.12 * sin(_time * 4.2)
	material.set_shader_parameter(&"glow", hot)
