extends StaticBody2D

var busy := false
var tick := 0
var nextTick := 60 # frames-ish

var gs: float

func fall():
	gs = GAME.INFO.Modifiers.timeScale
	# get into spot above
	# go down to random
	# move to dash()
	position = Vector2(16,-48)
	var movement = create_tween()
	var rot = create_tween()
	movement.parallel().tween_property(self, "position:y", randf_range(64.0, 476.0), .7/gs).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	rot.tween_property($Sprite, "rotation", deg_to_rad(-10), .4/gs).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	rot.tween_property($Sprite, "rotation", deg_to_rad(0), .6/gs).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	movement.tween_property(self, "position:x", -4, 1/gs).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
	movement.tween_callback(dash)
	
func dash():
	var tween = create_tween()
	tween.tween_property(self, "position:x", 1500, 1.2/gs).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await tween.finished
	busy = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_dt):
	tick += 1
	if busy:
		tick = 0
	elif tick >= nextTick:		
		# go go gooo
		busy = true
		nextTick = randi_range(90,180)
		fall()
