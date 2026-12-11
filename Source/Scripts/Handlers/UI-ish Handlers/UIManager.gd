# this script is meant to be for showing ui and setting it up

extends Control


@onready var GameNode = get_parent()

var UI:Dictionary = {}

func _ready():
	for uie in get_children():
		UI.set(uie.name, uie)
		var tempUie = uie.get_node("Template")
		if tempUie:
			UI.set(uie.name + "_temp", tempUie)

# external util
func get_UINode(name):
	return UI.get(name)


# Lives UI, completely resets on each frame could b optimised
func ResetLives():
	for uie in UI.get("lives").get_children():
		if uie.name != "Template":
			uie.queue_free()
			
	var change = GAME.INFO.Lives-pastLives
	#var 
	for ix in 3:
		
		var Clone = UI.get("lives_temp").duplicate()
		UI.get("lives").add_child(Clone)
		Clone.visible = true
		Clone.position.x = 32 * (ix+1)
		Clone.name = str(ix)
		
		if ix > change and change > 0:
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
		elif ix > GAME.INFO.Lives-1: 
			if ix > change and change <= 0:
				Clone.frame = 1
				Clone.scale = Vector2(1,1)
				Clone.modulate.a = 1
				var tween = create_tween()
				# big
				var ts = GAME.INFO.Modifiers.timeScale
				tween.tween_property(Clone, "scale", Vector2(.85,.85), .2*ts).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tween.parallel().tween_property(Clone, "modulate:a", .35, .2*ts)
			else:
				Clone.frame = 1
				Clone.modulate.a = .35
				Clone.scale = Vector2(.85,.85)

## Object UI
		## later change reset to update
##var StoredList = {}
##func UpdateUI.get("objs")(): #handles organising, creating new objects, all by comparing StoredList GAME.INFO.Objects
	##var newList = GAME.INFO.Objects
	##for ObjectGroup in GAME.INFO.Objects:
		##var groupID = GAME.object.get(ObjectGroup) or 5
		##for object in ObjectGroup:
			## compare 
	#StoredList = newList
			
func resetObjUI():
	for uie in UI.get("objs").get_children():
		if uie.name != "Template":
			uie.queue_free()
	print("hi")
	for ObjectGroup in GAME.INFO.Objects:
		#var groupID = GAME.object.get(ObjectGroup) or 5	# will b used for sorting
		var objects = GAME.INFO.Objects[ObjectGroup]
		print(ObjectGroup, objects)
		for obj in objects:
			print(obj)
			var Clone:Control = UI.get("objs_temp").duplicate()
			UI.get("objs").add_child(Clone)
			Clone.visible = true
			Clone.name = str(obj)
			
			Clone.objType = ObjectGroup
			Clone.objID = obj
			
			Clone.modulate.a = objects[obj].get("objectOpac") if objects[obj].has("objectOpac") else 1
			Clone.get_node("ItemIcon").texture = objects[obj].icon
	for object:Control in UI.get("objs").get_children():
		object.mouse_entered.connect(
			func():
				UI.get("descNode").text = localise.get_(object.objType, object.objID, "text")
				UI.get("descNode").visible = true
		)
		object.mouse_exited.connect(
			func():
				UI.get("descNode").visible = false
		)


# state menus
func stateUpdated():
	print(GAME.INFO.state)
	match GAME.INFO.state:
		GAME.states.intermission:
			print("hi")
			showShop()
		GAME.states.end:
			ShowEndMenu()
		
	# End screen
var prefixes = {}

func ShowEndMenu():
	UI.get("end").offset_transform_position.y = -590
	UI.get("end").visible = true
	var tween = create_tween()
	tween.tween_property(UI.get("end"), "offset_transform_position:y", 0, .4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for node in UI.get("end").get_children():
		if not GAME.INFO.has(node.name): continue
		node.text = prefixes[node.name] + str(GAME.INFO[node.name])

func pressEnd():
	GAME.INFO.Round.roundCount = 1
	GAME.HardReset()
	GameNode.ReadyRound()
	var tween = create_tween()
	tween.tween_property(UI.get("end"), "offset_transform_position:y", -590, .4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): UI.get("end").visible = false).set_delay(.4)

func showShop():
	UI.get("shop").setupShop.call()
	UI.get("shop").visible = true
	

# Update
var pastLives = 0
var lastCount = 0
var lastState = GAME.states.game
func _process(_d):
	UI.get("Label").text = ("Round: " + str(GAME.INFO.Round.roundCount))
	UI.get("descNode").position = UI.get("descNode").position.lerp(get_global_mouse_position()+Vector2(10,7), .1 + (GAME.INFO.Modifiers.timeScale-1) / 10)
	
	var count = 0
	for objGroup in  GAME.INFO.Objects:
		for obj in GAME.INFO.Objects[objGroup]:
			count  +=  1
	if count != lastCount:				resetObjUI()
	if GAME.INFO.Lives != pastLives: 	ResetLives()
	if GAME.INFO.state != lastState:	stateUpdated()
	pastLives = GAME.INFO.Lives
	lastState = GAME.INFO.state
	lastCount = count
		
func _input(event: InputEvent) -> void:
	GAME.GameCalculate("UI", {
		"keyPress": true,
		"inputEvent": event
	})
	
		
		
