extends Node

func _ready() -> void:
	var main_menu := get_tree().current_scene.find_child("MainMenu", true, false)
	if main_menu:
		main_menu.modulate.a = 0
		var tween := create_tween()
		tween.tween_property(main_menu, "modulate:a", 1, .5)
