extends Node

@onready var gameNode = get_node("../")
var procd = {} # name = connection?
var invframes = 0

func loselife():
	if invframes > 0 or GAME.INFO.Lives <= 0: return
	gameNode.LifeLost("enemy")
	invframes = 15

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	invframes -= 1 * clamp(delta, 0.4, 2)
	
	for child:Node2D in get_children():
		var hb = child.get_node("hurtbox")
		if not procd.has(child.name) and hb:
			procd[child.name] = true
			hb.mouse_entered.connect(loselife)
