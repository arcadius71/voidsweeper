extends Node2D

var Saved = false

func _ready() -> void:
	if not Saved:
		$Continue.modulate.a = .6
	
func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Source/minesweeper.tscn")

func _on_Continue_pressed():
	if Saved:
		get_tree().change_scene_to_file("res://Source/minesweeper.tscn")
	
func _on_quit_pressed() -> void:
	get_tree().quit()
