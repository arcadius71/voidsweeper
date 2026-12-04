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
	
	HUD.ShowEndMenu()

func LifeLost(): # Idea to zoom into the bomb then explode
	GAME.INFO.Round.roundCount = clamp(GAME.INFO.Round.roundCount-1, 0, 2**32)
	GAME.INFO.Round.wonBoards = clamp(GAME.INFO.Round.wonBoards-1, 0, 2**32)
	
	GAME.INFO.justDied = true
	GAME.INFO.Lives -= 1
	
	if GAME.INFO.Lives <= 0:
		GameLose()
	
	FlashRect.color = GAME.C.RED
	FlashRect.color.a = .5
	
	var tween = create_tween()
	tween.tween_property(FlashRect, "color:a", 0, 1)
	ReadyRound()
	

func RoundWin():
	var round = GAME.INFO.Round
	round.newRound = false
	if round.wonBoards == round.maxReached:
		round.newRound = true
		round.maxReached += 1
	
	round.lastshop -= 1
	round.wonBoards += 1
	round.roundCount += 1
	print(round.wonBoards, " ",round.roundCount, " ",round.maxReached, " ",round.newRound)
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

	ReadyRound()
	
	# Shop n such
	gInfo.Round.lastshop = 0
	gInfo.Stats.ShopsReached += 1
	
	var randItem = GAME.getNewObject("item")
	if not randItem: return
	GAME.AddObject("item", randItem.id)
	#title
	GAME.Events.append({
		"effect": true, # needed to make the effect man see it
		
		"type": "float",
		"pos": Vector2(GAME.WindowSettings["size"].x * 2/3, GAME.WindowSettings["size"].y * 1/6),
		"dir": Vector2(0,-10),
		"duration": 1.75,
		
		"text": localise.get_('item', randItem.id, "title")
	})
	#desc
	GAME.Events.append({
		"effect": true, # needed to make the effect man see it
		
		"type": "float",
		"pos": Vector2(GAME.WindowSettings["size"].x * 2/3, GAME.WindowSettings["size"].y * 1/6 + 16),
		"dir": Vector2(0,-10),
		"duration": 1.75,
		
		"text": localise.get_('item', randItem.id, "text")
	})

func ReadyRound():
	GAME.Reset()
	Board.Reset()
	
	Board.SetupBlank() 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	await GAME.LoadFromSave()
	ReadyRound()
	
