extends Node2D

@onready var Board = get_node("Minesweeper")
@onready var sfxManager = get_node("Sounds")
@onready var FlashRect:ColorRect = get_node("Flashes/FlashRect")
@onready var HUD = get_node("HUD")

func GameLose():
	# We js gonna copy balatro
	GAME.GameCalculate("GAME", {
		"gameLose": true,
	})
	
	#var speedTween = create_tween()
	#speedTween.tween_property(Engine, "time_scale", 0.001, .7).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_EXPO) # cool slow down effect
	HUD.ShowEndMenu()

func LifeLost(source = 'game'): # Idea to zoom into the bomb then explode
	GAME.INFO.justDied = true
	GAME.INFO.Lives -= 1
	
	if GAME.INFO.Lives <= 0:
		GameLose()
	
	FlashRect.color = GAME.C.RED
	FlashRect.color.a = .25
	
	
	if source == 'game':
		FlashRect.color.a = .5
		GAME.INFO.Round.roundCount = clamp(GAME.INFO.Round.roundCount-1, 0, 2**32)
		GAME.INFO.Round.wonBoards = clamp(GAME.INFO.Round.wonBoards-1, 0, 2**32)
		ReadyRound()
	elif source == '' and GAME.INFO.Shield > 0:
		GAME.INFO.justDied = false
		GAME.INFO.Lives += 1 # undo the stuff
		GAME.INFO.Shield -= 1
		FlashRect.color = GAME.C.CYAN
		FlashRect.color.a = .33
		
	var tween = create_tween()
	tween.tween_property(FlashRect, "color:a", 0, 1)
	

func RoundWin():
	var roundInfo = GAME.INFO.Round
	roundInfo.newRound = false
	if roundInfo.wonBoards == roundInfo.maxReached:
		roundInfo.newRound = true
		roundInfo.maxReached += 1
	
	roundInfo.lastshop -= 1
	roundInfo.wonBoards += 1
	roundInfo.roundCount += 1
	sfxManager.PlaySound("Win")
	
	if not GAME.INFO.justDied:
		GAME.INFO.Lives = clamp(GAME.INFO.Lives+1, 0, 3)
	
	GAME.INFO.justDied = false
	
	FlashRect.color = GAME.C.ARCANGLE
	FlashRect.color.a = .5
	
	var tween = create_tween()
	tween.tween_property(FlashRect, "color:a", 0, .35)
	Intermission()

func Intermission():
	var gInfo = GAME.INFO
	if gInfo.Round.wonBoards < 5 or ((gInfo.Round.wonBoards - gInfo.Stats.ShopsReached) % 5) != 0 or not gInfo.Round.newRound or gInfo.Round.lastshop >= -1: return ReadyRound()

	
	# Shop n such
	gInfo.Round.lastshop = 0
	gInfo.Stats.ShopsReached += 1
	
	ReadyRound()
	GAME.INFO.state = GAME.states.intermission
	print("hi from intermission() ", GAME.INFO.state)
	#var randItem = GAME.getNewObject("item")
	#if not randItem: return
	#GAME.AddObject("item", randItem.id)
	##title
	#GAME.Events.append({
		#"effect": true, # needed to make the effect man see it
		#
		#"type": "float",
		#"pos": Vector2(GAME.WindowSettings["size"].x * 2/3, GAME.WindowSettings["size"].y * 1/6),
		#"dir": Vector2(0,-10),
		#"duration": 1.75,
		#
		#"text": localise.get_('item', randItem.id, "title")
	#})
	##desc
	#GAME.Events.append({
		#"effect": true, # needed to make the effect man see it
		#
		#"type": "float",
		#"pos": Vector2(GAME.WindowSettings["size"].x * 2/3, GAME.WindowSettings["size"].y * 1/6 + 16),
		#"dir": Vector2(0,-10),
		#"duration": 1.75,
		#
		#"text": localise.get_('item', randItem.id, "text")
	#})

func ReadyRound():
	GAME.Reset()
	Board.Reset()
	
	Board.SetupBlank() 
	GAME.GameCalculate("GAME", {
		"boardReset": true,
	})

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	await GAME.LoadFromSave()
	ReadyRound()
