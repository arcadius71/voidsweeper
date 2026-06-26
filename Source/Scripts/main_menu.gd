extends Node2D

var Saved = false

func _ready() -> void:
	$"Frame/ButtonVisual".frame = 0 if Saved else 1

func _process(_delta: float) -> void:
	pass

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Source/minesweeper.tscn")

func _on_Continue_pressed():
	if Saved:
		get_tree().change_scene_to_file("res://Source/minesweeper.tscn")

func _on_options_pressed() -> void:
	print("Show Options Here")

func _on_bestiary_pressed() -> void:
	print("Show Bestiary Here")
	
func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_button_hover():
	pass
	
func _on_button_unhover():
	pass
