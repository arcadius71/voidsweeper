extends StaticBody2D

@onready var shork:Sprite2D = get_node("Sprite")
@onready var circ:Sprite2D = get_node("Circle")

var busy := false
var state := "idle" # idle, chase
var mousePos := Vector2(0,0)

var pointReached := true
var gotoPoint: Vector2

func GoToPoint(point=null): # basically does nothing but okay
	gotoPoint = point if point else Vector2(randf_range(15, 945), randf_range(7, 533))

func _process(_dt):
	circ.rotate(deg_to_rad(1))
	if pointReached:
		pointReached = false
		match state:
			"chase":
				state = "idle"
			"idle":
				GoToPoint()
	match state:
		"chase":
			circ.rotate(deg_to_rad(1))
			shork.rotation = lerp(shork.rotation, get_angle_to(mousePos), .1)
		"idle":
			shork.rotation = lerp(shork.rotation, get_angle_to(gotoPoint), .1)
		
	if gotoPoint and not pointReached and not busy:
		position = position.move_toward(gotoPoint, 1.5) if state == "idle" else position.lerp(gotoPoint, .12)
		var d = position.distance_to(gotoPoint)
		if d < .5 and d > -.5:
			pointReached = true

func _mouse_enter() -> void:
	if state == "idle":
		state = "chase"
		busy = true	
		mousePos = position.lerp(get_global_mouse_position(),2)
		await get_tree().create_timer(.5).timeout
		busy = false
		GoToPoint(mousePos)
