extends Node2D

func _ready():
	$Cover.visible = true
	var tween := create_tween()
	tween.tween_property($Cover, "modulate:a", 0, .2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await get_tree().create_timer(.5).timeout
