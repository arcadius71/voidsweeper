extends Node2D

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _draw() -> void:
	var mouse := get_local_mouse_position()
	draw_circle(mouse, 10, Color.WHITE)
	draw_circle(mouse, 6, Color.BLACK)

func _process(_delta: float) -> void:
	queue_redraw()
