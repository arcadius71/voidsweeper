extends StaticBody2D

@onready var MineSweeper:TileMapLayer = get_node("/root/Main/Minesweeper") if get_node("/root/").has_node("Main") else null

var busy := false
var oldstate: String
var state := "rest" # rest, moveto, nibble, held
var restTimer := 5

var mouseOn := false

var gotoPoint: Vector2


# Called when the node enters the scene tree for the first time.
func startNibble():
	position.x = randf_range(265.00, 695.00)
	var topbottom = randf()>.5
	position.y = -32.0 if topbottom else 576.0 #under or above screen
	
	var bs = GAME.INFO.BoardSize
	gotoPoint = MineSweeper.to_global(MineSweeper.map_to_local(Vector2i(bs[0]-1, bs[1]-1))) # random cell
	oldstate = "rest" #so moveto state knows whats next 
	state = "moveto"

func nibble():
	pass

func reset():
	pass

func _process(_delta):
	print("hi?")
	if not MineSweeper: return
	
	if state == "rest":
		restTimer -= 1
		print(restTimer)
		if restTimer > 0: return
		startNibble()
		print("startnibbling")
	elif state == "moveto":
		position = position.lerp(gotoPoint, .008)
		print("moving")
		var dist = position.distance_to(gotoPoint)
		if dist < .5 and dist > -.5:
			position = gotoPoint
			if oldstate == "rest": reset()
			if oldstate == "held": nibble()
		
	elif state == "nibble":
		pass
	elif state == "held":
		position = get_global_mouse_position()

func _input(event: InputEvent):
	if (event is InputEventMouseButton and
		event.button_index == MouseButton.MOUSE_BUTTON_LEFT and 
		mouseOn):
		state = "held" if event.pressed else "rest"
		oldstate = "held" if not event.pressed and state == "held" else oldstate

func _mouse_enter():
	mouseOn = true
func _mouse_exit():
	mouseOn = false
