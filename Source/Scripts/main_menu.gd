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
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property($Cover, "modulate:a", 1, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tween.tween_property($Theme, "volume_db", -80, 1)
		tween.tween_property($Waves, "volume_db", -80, .6)
		play.play()
		youreTrans = true
		await get_tree().create_timer(1).timeout
		GD.resetData()
		GD.fromcontinue = false
		get_tree().change_scene_to_file("res://Source/minesweeper.tscn")

func _on_Continue_pressed():
	if Saved and not youreTrans:
		var tween := create_tween()
		tween.tween_property($Cover, "modulate:a", 1, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		youreTrans = true
		play.play()
		await get_tree().create_timer(1).timeout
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
