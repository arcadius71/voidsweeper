extends Node2D

@onready var Board = get_node("Minesweeper")
@onready var sfxManager = get_node("Sounds")
@onready var FlashRect:ColorRect = get_node("Flashes/FlashRect")
@onready var HUD = get_node("HUD")

func GameLose():
	# We js gonna copy balatro
	HUD.ShowEndMenu()
	GAME.INFO.state = GAME.states.end

func LifeLost(): # Idea to zoom into the bomb then explode
	GAME.INFO.Round -= 1
	GAME.INFO.justDied = true
	GAME.INFO.Lives -= 1
	
	if GAME.INFO.Lives <= 0:
		GameLose()
	
	FlashRect.color = GAME.C.RED
	FlashRect.color.a = .75
	
	var tween = create_tween()
	tween.tween_property(FlashRect, "color:a", 0, .75)
	ReadyRound()
	

func RoundWin():
	GAME.INFO.Round += 1
	sfxManager.PlaySound("Win")
	
	if not GAME.INFO.justDied:
		GAME.INFO.Lives = clamp(GAME.INFO.Lives+1, 0, 3)
	
	GAME.INFO.justDied = false
	
	FlashRect.color = GAME.C.ARCANGLE
	FlashRect.color.a = .5
	
	var tween = create_tween()
	tween.tween_property(FlashRect, "color:a", 0, .25)
	Intermission()

func Intermission():
	if GAME.INFO.Round != 5 or GAME.INFO.Round < 5 or not GAME.INFO.Round % floori(5 + GAME.INFO.Round * .25): return ReadyRound()
	GAME.INFO.state = GAME.states.intermission
	# Shop n such

func ReadyRound():
	GAME.INFO.state = GAME.states.game
	GAME.Reset()
	Board.Reset()
	
	Board.SetupBlank()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ReadyRound()
