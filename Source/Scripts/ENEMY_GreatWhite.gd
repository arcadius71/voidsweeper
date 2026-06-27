extends StaticBody2D

@onready var anim = $Anim

var movement = "idle"

func _process(_delta: float) -> void:
	if movement == "idle":
		if position.distance_to(get_local_mouse_position()):
			pass
