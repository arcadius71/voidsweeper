extends Control

@onready var liveUI = get_node("Lives")
@onready var HealthTemplate:Sprite2D = liveUI.get_node("Template")

@onready var objectUI:Control = get_node("ObjectUI")
@onready var descNode:Label = get_node("description")


@onready var GameNode = get_parent()

@onready var endUI:Control = get_node("EndUI")


# Lives UI, completely resets on each frame could b optimised
func ResetLives():
	for uie in liveUI.get_children():
		if uie.name != "Template":
			uie.queue_free()
	for ix in GAME.INFO.Lives+ 1: # starts at 0 reminder
		if ix >= 3 or GAME.INFO.Lives == 0: break
		var Clone = HealthTemplate.duplicate()
		liveUI.add_child(Clone)
		Clone.visible = true
		Clone.position.x = 32 * (ix+1)
		Clone.name = str(ix)
		
		if ix > GAME.INFO.Lives-1:
			Clone.frame = 1
			Clone.modulate.a = .35
			Clone.scale = Vector2(.85,.85)
		elif ix > GAME.INFO.Lives-2 and GAME.INFO.Lives > pastLives and pastLives > 0: #   #priorities
			Clone.modulate.a = .35
			var tween = create_tween()
			# big
			var ts = GAME.INFO.Modifiers.timeScale
			tween.tween_property(Clone, "scale", Vector2(1.3, 1.3), .2*ts).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tween.parallel().tween_property(Clone, "rotation", deg_to_rad(8), .2*ts).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tween.parallel().tween_property(Clone, "modulate:a", 1, .2*ts)
			
			# back out FAKE because i want an ease in
			tween.tween_property(Clone, "scale", Vector2(.8,.8), .2*ts).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tween.parallel().tween_property(Clone, "rotation",deg_to_rad(-4), .2*ts).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			
			# back out yea
			tween.tween_property(Clone, "scale", Vector2(1,1), .2*ts).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
			tween.parallel().tween_property(Clone, "rotation", 0, .2*ts).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

# Object UI
		# later change reset to update
#var StoredList = {}
#func UpdateObjectUI(): #handles organising, creating new objects, all by comparing StoredList GAME.INFO.Objects
	#var newList = GAME.INFO.Objects
	#for ObjectGroup in GAME.INFO.Objects:
		#var groupID = GAME.object.get(ObjectGroup) or 5
		#for object in ObjectGroup:
			# compare 
	#StoredList = newList
			
func resetObjUI():
	for uie in objectUI.get_children():
		if uie.name != "Template":
			uie.queue_free()
	
	for ObjectGroup in GAME.INFO.Objects:
		var groupID = GAME.object.get(ObjectGroup) or 5
		var objects = GAME.INFO.Objects[ObjectGroup]
		for obj in objects:
			var Clone:Control = objectUI.get_node("Template").duplicate()
			objectUI.add_child(Clone)
			Clone.visible = true
			Clone.name = str(obj)
			
			Clone.objType = ObjectGroup
			Clone.objID = obj
			
			Clone.modulate.a = objects[obj].get("objectOpac") if objects[obj].has("objectOpac") else 1
			Clone.get_node("ItemIcon").texture = objects[obj].icon
	for object:Control in objectUI.get_children():
		object.mouse_entered.connect(
			func():
				descNode.text = localise.get_(object.objType, object.objID, "text")
				descNode.visible = true
		)
		object.mouse_exited.connect(
			func():
				descNode.visible = false
		)

# End menu
var prefixes = {}

func ShowEndMenu():
	endUI.offset_transform_position.y = -590
	endUI.visible = true
	var tween = create_tween()
	tween.tween_property(endUI, "offset_transform_position:y", 0, .4*GAME.INFO.Modifiers.timeScale).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for node in endUI.get_children():
		if not GAME.INFO.has(node.name): continue
		node.text = prefixes[node.name] + str(GAME.INFO[node.name])

func pressEnd():
	GAME.INFO.Round.roundCount = 1
	GAME.HardReset()
	GameNode.ReadyRound()
	var tween = create_tween()
	tween.tween_property(endUI, "offset_transform_position:y", -590, .4*GAME.INFO.Modifiers.timeScale).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): endUI.visible = false).set_delay(.4)

var glitchCharacters = ["@", "!", "#", "$", "%", "&"]
var baseText = {}
var shownText = {}

# Update
var pastLives = 0
var lastCount = 0
func _process(_d):
	get_node("Label").text = ("Round: " + str(GAME.INFO.Round.roundCount))
	descNode.position = descNode.position.lerp(get_global_mouse_position()+Vector2(10,7), .1 + (GAME.INFO.Modifiers.timeScale-1) / 10)
	
	if GAME.INFO.Objects.item.size() != lastCount: 	resetObjUI()
	if GAME.INFO.Lives != pastLives: 				ResetLives()
	pastLives = GAME.INFO.Lives
	lastCount = GAME.INFO.Objects.item.size()

func _ready():
	for node in endUI.get_children():
		if not GAME.INFO.has(node.name): continue
		prefixes[node.name] = node.text
		
func _input(event: InputEvent) -> void:
	GAME.GameCalculate("UI", {
		"keyPress": true,
		"inputEvent": event
	})
		
		
