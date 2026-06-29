extends Node2D

func _ready():

	$Cover.modulate.a = 1
	var tween := create_tween()
	tween.tween_property($Theme, "volume_db", -80, 0)
	tween.tween_property($Cover, "modulate:a", 0, .4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property($Theme, "volume_db", 0, .4)
	await get_tree().create_timer(.5).timeout
