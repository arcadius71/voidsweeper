extends Control

var t := 0.0
var random_offsets := {}   # wobbler -> persistent random offset
var base_positions := {}   # wobbler -> fixed anchor point, captured once

func _ready() -> void:
	pass

func _get_random_offset(wobbler) -> float:
	if not random_offsets.has(wobbler):
		random_offsets[wobbler] = randf_range(0.0, TAU)
	return random_offsets[wobbler]

func _get_base_position(wobbler) -> Vector2:
	if not base_positions.has(wobbler):
		base_positions[wobbler] = wobbler.position  # anchor, never overwritten
	return base_positions[wobbler]

func _process(delta: float) -> void:
	t += delta
	for wobbler: TextureButton in %SHOPUI.get_children():
		var lt = t + _get_random_offset(wobbler)
		var pos = _get_base_position(wobbler)  # always the SAME fixed point

		wobbler.position = Vector2(
			pos.x + 14 * sin(lt + PI / 2),
			pos.y + 14 * sin(2 * lt)
		)

	if t >= TAU:
		t -= TAU
