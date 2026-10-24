extends Control

@onready var liveUI = get_node("Lives")
@onready var Template:Sprite2D = liveUI.get_node("Template")
@onready var GameNode = get_parent()

@onready var endUI:Control = get_node("EndUI")

# Lives UI
func ResetLives():
	for uie in liveUI.get_children():
		if uie.name != "Template":
			uie.queue_free()
	
	print(GAME.INFO.Lives + 1)
	for ix in GAME.INFO.Lives+ 1: # starts at 0 reminder
		if ix >= 3 or GAME.INFO.Lives == 0: break
		var Clone = Template.duplicate()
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
			tween.tween_property(Clone, "scale", Vector2(1.3, 1.3), .2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tween.parallel().tween_property(Clone, "rotation", deg_to_rad(8), .2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tween.parallel().tween_property(Clone, "modulate:a", 1, .2)
			
			# back out FAKE because i want an ease in
			tween.tween_property(Clone, "scale", Vector2(.8,.8), .2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tween.parallel().tween_property(Clone, "rotation",deg_to_rad(-4), .2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			
			# back out yea
			tween.tween_property(Clone, "scale", Vector2(1,1), .2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
			tween.parallel().tween_property(Clone, "rotation", 0, .2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


var prefixes = {}

# End menu
func ShowEndMenu():
	endUI.offset_transform_position.y = -590
	endUI.visible = true
	var tween = create_tween()
	tween.tween_property(endUI, "offset_transform_position:y", 0, .4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for node in endUI.get_children():
		if not GAME.INFO.has(node.name): continue
		node.text = prefixes[node.name] + str(GAME.INFO[node.name])

func pressEnd():
	GAME.INFO.Round = 1
	GAME.HardReset()
	GameNode.ReadyRound()
	var tween = create_tween()
	tween.tween_property(endUI, "offset_transform_position:y", -590, .4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): endUI.visible = false).set_delay(.4)

var glitchCharacters = ["@", "!", "#", "$", "%", "&"]
var baseText = {}
var shownText = {}

func GlitchText(t):
	var letters = []
	for i in t.length():
		if t[i].to_upper() != t[i].to_lower():
			letters.append(i)
	if letters.size() > 0 and randf() < 0.1:
		var i = letters.pick_random()
		t = t.substr(0, i) + glitchCharacters.pick_random() + t.substr(i + 1)
	return t

func UnfinishedText(t):
	if Time.get_ticks_msec() / 500 % 2 == 0:
		t += "|"
	return t

func TextUpdate(p):
	for obj in p.get_children():
		if obj is CustomLabels: # custom label class ^^
			var id = obj.get_instance_id()
			if not shownText.has(id) or obj.text != shownText[id]:
				baseText[id] = obj.text # add new text objects
			
			var t = baseText[id]
			if obj.Glitch:
				t = GlitchText(t) # add glitch
			if obj.Unfinished:
				t = UnfinishedText(t) # add the lil line thingy | <--
			obj.text = t
			shownText[id] = t
		TextUpdate(obj) # Recursive
		
# Update
var pastLives = 0
func _process(_d):
	TextUpdate(self)
	
	if GAME.INFO.Lives == pastLives: return
	ResetLives()
	pastLives = GAME.INFO.Lives

func _ready():
	for node in endUI.get_children():
		if not GAME.INFO.has(node.name): continue
		prefixes[node.name] = node.text
		
		
