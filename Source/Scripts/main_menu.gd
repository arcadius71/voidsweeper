extends Node2D

@onready var Saved = GD.gameRound > 0
@onready var click = $SFX/clickSound
@onready var play = $SFX/startSound

var youreTrans = false

func _ready() -> void:
	$"Frame/ButtonVisual".frame = 0 if Saved else 1
	$Theme.seek(1.5)
	GD.saveData()
	
func _on_start_pressed() -> void:
	if not youreTrans:
		play.play()
		youreTrans = true
		GD.resetData()
		GD.fromcontinue = false
		get_tree().change_scene_to_file("res://Source/minesweeper.tscn")

func _on_Continue_pressed():
	if Saved and not youreTrans:
		youreTrans = true
		play.play()
		GD.fromcontinue = true
		get_tree().change_scene_to_file("res://Source/minesweeper.tscn")

func _on_options_pressed() -> void:
	click.play()
	print("Show Options Here")

func _on_bestiary_pressed() -> void:
	click.play()
	print("Show Bestiary Here")
	
func _on_quit_pressed() -> void:
	click.play()
	get_tree().quit()

func _on_button_hover():
	pass
	
func _on_button_unhover():
	pass
