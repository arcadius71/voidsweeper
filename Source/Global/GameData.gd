extends Node

const SAVE_PATH := "user://savegame.save"

var gameRound := 0
var depth := 0
var lives := 3 # In the future be 3
var CELL_ROWS := 5
var CELL_COLUMNS := 5
var MINE_COUNT := 3
var curChapt := 0
var lastround := 0
var gameOver := false
var loss := false

var currentCells: Array[int] = []
var revealedCells: Array[bool] = []
var flaggedCells: Array[bool] = []

var minesPlaced = false
var fromcontinue = false

var enemies := []
var Biome := "Base"
var gameTime := 0

func _ready() -> void:
	print(ProjectSettings.globalize_path("user://savegame.save"))
	loadData()

func saveData() -> void:
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if save_file == null:
		push_error("GameData: could not open save file for writing (%s)" % error_string(FileAccess.get_open_error()))
		return

	var data := {
		"gameRound": gameRound,
		"depth": depth,
		"currentCells": currentCells,
		"revealedCells": revealedCells,
		"flaggedCells": flaggedCells,
		"minesPlaced": minesPlaced,
		"enemies": enemies,
		"Biome": Biome,
		"gameTime": gameTime,
		"lives": lives,
	}

	save_file.store_line(JSON.stringify(data))
	save_file.close()

func loadData() -> bool:
	print("Hello")
	if not FileAccess.file_exists(SAVE_PATH):
		print('agerfv')
		return false

	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if save_file == null:
		push_error("GameData: could not open save file for reading (%s)" % error_string(FileAccess.get_open_error()))
		return false

	var line := save_file.get_line()
	save_file.close()

	var parsed = JSON.parse_string(line)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("GameData: save file was empty or corrupt, ignoring it.")
		return false

	gameRound = parsed.get("gameRound", 0)
	depth = parsed.get("depth", 0)

	currentCells.clear()
	for v in parsed.get("currentCells", []):
		currentCells.append(int(v))

	revealedCells.clear()
	for v in parsed.get("revealedCells", []):
		revealedCells.append(bool(v))

	flaggedCells.clear()
	for v in parsed.get("flaggedCells", []):
		flaggedCells.append(bool(v))

	minesPlaced = parsed.get("minesPlaced", false)
	#enemies = parsed.get("enemies", [])
	#Biome = parsed.get("Biome", "Base")
	#pastBiomes = parsed.get("pastBiomes", ["Base"])
	gameTime = parsed.get("gameTime", 0)
	lives = parsed.get("lives", 1)
	
	print(gameRound, " <round> ", depth, " <depth> ", currentCells, " <cells> ", revealedCells, " <revCells> ", flaggedCells, " <flagCells> ", minesPlaced, " <mineplaced>")
	
	return true

func hasSaveFile() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func deleteSaveFile() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

func resetData() -> void:
	gameRound = 0
	depth = 0
	lives = 3 # In the future be 3
	gameOver = false
	loss = false

	currentCells = []
	revealedCells = []
	flaggedCells = []

	minesPlaced = false
	fromcontinue = false

	enemies = []
	Biome = "Base"
	gameTime = 0
	#if Bool:
	saveData() # gotta save so u cant just go back to old save
